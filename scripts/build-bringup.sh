#!/bin/bash
# Reproducible compile of the initial Herolte mainline foundation.
# This script intentionally does not create or flash a Samsung boot image.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
BUILD_DIR=${BUILD_DIR:-"$ROOT/build"}
OUT_DIR=${OUT_DIR:-"$ROOT/out"}
MODE=${1:-all}
JOBS=${JOBS:-$(nproc)}

LINUX_VERSION=6.17
LINUX_SHA256=9b607166a1c999d8326098121222feb080a20a3253975fcdfa2de96ba7f757a7
LINUX_URL=https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${LINUX_VERSION}.tar.xz
UNILOADER_COMMIT=b562da46f625979f91ef2cd30242d90721d0d185
UNILOADER_SHA256=086fe24b79ad8ba3e1f5eed877386bd98ac5655095854181df1e86be510cf732
UNILOADER_URL=https://codeload.github.com/ivoszbg/uniLoader/tar.gz/$UNILOADER_COMMIT
TC_VERSION=14.2.rel1
TC_NAME=arm-gnu-toolchain-${TC_VERSION}-x86_64-aarch64-none-linux-gnu
TC_URL=https://developer.arm.com/-/media/Files/downloads/gnu/14.2.rel1/binrel/${TC_NAME}.tar.xz
TC_SHA256=47aeefc02b0ee39f6d4d1812110952975542d365872a7474b5306924bca4faa1

SRC=$BUILD_DIR/linux-$LINUX_VERSION
UNI=$BUILD_DIR/uniLoader
export ARCH=arm64 LC_ALL=C

case "$MODE" in
	all|dtb|loader|fetch) ;;
	*) echo "usage: $0 [all|dtb|loader|fetch]" >&2; exit 2 ;;
esac

for cmd in curl tar xz sha256sum make gcc flex bison bc python3 gzip git install; do
	command -v "$cmd" >/dev/null || { echo "missing host tool: $cmd" >&2; exit 1; }
done
mkdir -p "$BUILD_DIR" "$OUT_DIR"

download_verify() {
	local url=$1 sha=$2 dest=$3
	if [ ! -f "$dest" ]; then
		curl -fL --retry 5 --retry-all-errors "$url" -o "$dest.part"
		mv "$dest.part" "$dest"
	fi
	echo "$sha  $dest" | sha256sum -c -
}

prepare_toolchain() {
	if [ -z "${CROSS_COMPILE:-}" ]; then
		TC=$BUILD_DIR/toolchain/$TC_NAME/bin/aarch64-none-linux-gnu-
		if [ ! -x "${TC}gcc" ]; then
			download_verify "$TC_URL" "$TC_SHA256" "$BUILD_DIR/toolchain.tar.xz"
			mkdir -p "$BUILD_DIR/toolchain"
			tar -xJf "$BUILD_DIR/toolchain.tar.xz" -C "$BUILD_DIR/toolchain"
		fi
		CROSS_COMPILE=$TC
	fi
	command -v "${CROSS_COMPILE}gcc" >/dev/null || {
		echo "cross compiler not found: ${CROSS_COMPILE}gcc" >&2; exit 1;
	}
	export CROSS_COMPILE
}

prepare_linux() {
	if [ ! -f "$SRC/Makefile" ]; then
		download_verify "$LINUX_URL" "$LINUX_SHA256" "$BUILD_DIR/linux-$LINUX_VERSION.tar.xz"
		rm -rf "$SRC"
		tar -xJf "$BUILD_DIR/linux-$LINUX_VERSION.tar.xz" -C "$BUILD_DIR"
	fi
	if [ ! -f "$SRC/.herolight-patches-applied" ]; then
		while IFS= read -r patch; do
			[ -n "$patch" ] || continue
			git -C "$SRC" apply --check "$ROOT/kernel/patches/6.17/$patch"
			git -C "$SRC" apply "$ROOT/kernel/patches/6.17/$patch"
		done < "$ROOT/kernel/patches/6.17/series"
		sha256sum "$ROOT/kernel/patches/6.17/series" > "$SRC/.herolight-patches-applied"
	fi
}

configure_linux() {
	make -C "$SRC" defconfig
	(
		cd "$SRC"
		scripts/kconfig/merge_config.sh -m .config \
			"$ROOT/kernel/configs/herolte-bringup.config"
	)
	make -C "$SRC" olddefconfig
	python3 - "$SRC/.config" "$ROOT/kernel/configs/herolte-bringup.config" <<'PY'
import re
import sys
from pathlib import Path

def settings(path):
    result = {}
    for line in Path(path).read_text().splitlines():
        match = re.match(r'(CONFIG_\w+)=(.*)', line)
        if match:
            result[match[1]] = match[2]
        match = re.match(r'# (CONFIG_\w+) is not set', line)
        if match:
            result[match[1]] = 'n'
    return result

actual = settings(sys.argv[1])
requested = settings(sys.argv[2])
errors = [f'{key}: requested {value}, got {actual.get(key, "missing")}'
          for key, value in requested.items() if actual.get(key) != value]
if errors:
    raise SystemExit('final kernel config mismatch:\n' + '\n'.join(errors))
print(f'CONFIG_OK: all {len(requested)} fragment settings survived olddefconfig')
PY
}

build_dtb() {
	make -C "$SRC" -j"$JOBS" exynos/exynos8890-herolte.dtb
	install -m644 "$SRC/arch/arm64/boot/dts/exynos/exynos8890-herolte.dtb" "$OUT_DIR/"
	install -m644 "$SRC/.config" "$OUT_DIR/herolte-bringup.config"
}

build_kernel() {
	make -C "$SRC" -j"$JOBS" Image
	install -m644 "$SRC/arch/arm64/boot/Image" "$OUT_DIR/Image"
	build_dtb
}

prepare_uniloader() {
	if [ ! -f "$UNI/Makefile" ]; then
		archive=$BUILD_DIR/uniLoader-$UNILOADER_COMMIT.tar.gz
		download_verify "$UNILOADER_URL" "$UNILOADER_SHA256" "$archive"
		rm -rf "$UNI" "$BUILD_DIR/uniLoader-$UNILOADER_COMMIT"
		tar -xzf "$archive" -C "$BUILD_DIR"
		mv "$BUILD_DIR/uniLoader-$UNILOADER_COMMIT" "$UNI"
	fi
}

build_loader() {
	[ -s "$OUT_DIR/Image" ] && [ -s "$OUT_DIR/exynos8890-herolte.dtb" ] || {
		echo "build the kernel and DTB first: $0 all" >&2; exit 1;
	}
	prepare_uniloader
	mkdir -p "$UNI/blob"
	cp "$OUT_DIR/Image" "$UNI/blob/Image"
	cp "$OUT_DIR/exynos8890-herolte.dtb" "$UNI/blob/dtb"
	# uniLoader requires this input while patching linux,initrd-* into the DTB.
	# It is an empty development placeholder, not a ztOS initramfs or rootfs.
	printf '' | gzip -n > "$UNI/blob/ramdisk"
	make -C "$UNI" ARCH=aarch64 herolte_defconfig
	make -C "$UNI" ARCH=aarch64 -j"$JOBS"
	install -m644 "$UNI/uniLoader" "$OUT_DIR/uniLoader"
	install -m644 "$UNI/uniLoader.gz" "$OUT_DIR/uniLoader.gz"
}

prepare_toolchain
prepare_linux
[ "$MODE" = fetch ] || configure_linux
case "$MODE" in
	fetch) ;;
	dtb) build_dtb ;;
	loader) build_loader ;;
	all) build_kernel; build_loader ;;
esac

if [ "$MODE" != fetch ]; then
	(cd "$OUT_DIR" && sha256sum Image exynos8890-herolte.dtb uniLoader 2>/dev/null || true)
	echo "BUILD_OK: compile-tested development artifacts only; no flashable image produced."
fi

# ztOS device layer for Samsung Galaxy S7 (Herolight)

Native ztOS device-layer development for the **Samsung Galaxy S7 SM-G930W8**.
Samsung and existing Linux/Android projects call this device family **herolte**;
the Canadian model is detected as **heroltebmc** by the downstream device source.
“Herolight” is the ztOS port name.

**Status: untested. No phone has booted this repository. No flashable image or
release is published here.** The current milestone is a reproducible compile of
the existing mainline Herolte foundation and a clean ztOS device-layer skeleton.

## What is here

| Path | Purpose |
| --- | --- |
| `layer.sh` | Installs this device layer into the ztOS GSI build |
| `vendor/ztos/manifest.toml` | Minimal ztOSIAL identity; unsupported interfaces stay absent |
| `overlay/`, `packages.txt` | Device-specific rootfs additions and package requirements |
| `kernel/patches/6.17/` | Ivaylo Ivanov's 23-patch Exynos 8890/Herolte series plus one marked local integration patch |
| `kernel/configs/herolte-bringup.config` | Conservative A53-only, simplefb/MMC/USB/ramoops configuration |
| `scripts/build-bringup.sh` | Downloads pinned sources, applies patches and compiles development artifacts |
| `registry/device.toml` | Draft for a separate `Zerone-Laboratories/ztos-devices` PR |
| `docs/` | Hardware facts, bring-up order, upstream review checklist and compile validation |

The build produces `Image`, `exynos8890-herolte.dtb` and `uniLoader`. It does
**not** produce a Samsung `boot.img`: final packaging must be derived from a
known-good SM-G930W8 BOOT or RECOVERY image rather than guessed.

## Build

Host tools: Bash, Python 3, Git, curl, tar, xz, gzip, make, GCC, flex, bison,
bc and OpenSSL development headers. The script downloads Arm's official
14.2.Rel1 AArch64 toolchain and verifies its SHA-256 digest.

```sh
# Check repository structure and metadata.
bash scripts/check.sh

# Fast milestone: configure the kernel and compile only the Herolte DTB.
bash scripts/build-bringup.sh dtb

# Full compile: kernel Image, DTB and Herolte uniLoader.
bash scripts/build-bringup.sh all
```

Outputs are written to `out/`; downloaded sources and intermediate objects stay
under `build/`. Both directories are ignored by Git. Set `BUILD_DIR`, `OUT_DIR`,
`JOBS` or `CROSS_COMPILE` to override the defaults.

## Hardware boundary

- Exynos 8890: four Mongoose M1 and four Cortex-A53 cores; Mali-T880 MP12.
- The initial mainline DTS exposes **only the A53 cluster** because of an M1
  TLB-conflict erratum. `maxcpus=4` is intentional, not a performance choice.
- `simple-framebuffer` reuses the bootloader's display state. It is not a native
  DECON/DSI panel driver.
- The initial DTS has microSD/MMC and USB peripheral support, not internal UFS.
- Its S6SA552 touch compatible and S2MPS16/MAX77838 power compatibles do not have
  matching drivers in pristine Linux 6.17. They are not advertised as working.
- The proposed DTS targets SM-G930F. W8 panel, touch, PMIC, firmware, memory
  reservations and DTB selection still need device-specific verification.

See `docs/hardware.md` and `docs/bring-up.md` before touching a phone.

## Safety

Do not flash arbitrary build output. Do not write SBOOT, PARAM, EFS, CPEFS,
RADIO or the partition table during initial bring-up. Keep stock SYSTEM/VENDOR
available for Samsung userspace components. EFS/CPEFS contain calibration and
identity data; never expose them through USB mass storage or publish their
contents. Download mode is not guaranteed after S-Boot corruption.

## Upstream review

This repository follows the requested-changes review at
<https://github.com/Zerone-Laboratories/ztOS/pull/9>. The old repository-
replacing branch, `PUSH-SIMPLE.bat`, opaque hosted installer, Android build
files, nonexistent releases and contradictory rootfs settings are intentionally
not carried over. See `docs/upstream-review.md`.

Status promotion is evidence-based: `untested` → `boots` only when ztMETRO,
display and touch work on the phone → `tested` after the hardware checklist.

## Attribution and license

The imported kernel patches are by **Ivaylo Ivanov** and retain their original
GPL-2.0-or-later/BSD-style file notices and source links. uniLoader is GPL-2.0
and remains an external pinned dependency, not copied into this repository.
Original device-layer scripts and documentation are GPL-3.0-or-later; see
`LICENSE`.

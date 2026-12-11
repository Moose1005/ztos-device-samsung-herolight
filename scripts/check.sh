#!/bin/bash
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"

bash -n layer.sh scripts/build-bringup.sh scripts/check.sh
python3 - <<'PY'
from pathlib import Path
import tomllib
for name in ('vendor/ztos/manifest.toml', 'registry/device.toml'):
    with Path(name).open('rb') as f:
        tomllib.load(f)
series = Path('kernel/patches/6.17/series').read_text().splitlines()
assert len(series) == 24, f'expected 24 patches, found {len(series)}'
assert len(series) == len(set(series)), 'duplicate patch entries'
for index, patch in enumerate(series):
    p = Path('kernel/patches/6.17') / patch
    text = p.read_text()
    assert 'diff --git ' in text, f'no diff in {patch}'
    if index < 23:
        assert 'Source: https://lkml.iu.edu/' in text, f'no source in {patch}'
    else:
        assert 'Origin: local Herolight integration patch' in text, f'no origin in {patch}'
    assert '@xxxx' not in text, f'redacted address remains in {patch}'
assert Path('overlay/etc/ztos/target').read_text() == 'herolight\n'
print('metadata: valid TOML, target, 23 sourced patches and one local patch')
PY

for forbidden in PUSH-SIMPLE.bat device/herolight/BoardConfig.mk device/herolight/device.mk; do
	[ ! -e "$forbidden" ] || { echo "forbidden legacy file: $forbidden" >&2; exit 1; }
done
if grep -RniE 'kimi\.page|/dev/sda25|herolight-alpha1|starlte-alpha2' \
	--exclude-dir=.git --exclude-dir=docs --exclude='check.sh' .; then
	echo 'stale installer, rootfs or release reference found' >&2
	exit 1
fi

echo "CHECK_OK: repository policy and static validation passed"

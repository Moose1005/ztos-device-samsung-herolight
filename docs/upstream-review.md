# Upstream requested-changes checklist

Source: Ometh Abeyrathne's October 29, 2026 review on
<https://github.com/Zerone-Laboratories/ztOS/pull/9>. The review requested
changes while explicitly welcoming a Galaxy S7 port and offering device-port
help. This file tracks the implementation requirements, not personal status.

| Request | Current state |
| --- | --- |
| Do not replace the main ztOS repository or its S9 files | Separate device repository; no monorepo changes |
| Create a native device repository | This repository |
| Include `layer.sh` and ztOSIAL manifest | Minimal versions included |
| Include `overlay/` and `packages.txt` | Included; no unproven packages/backends |
| Put kernel config, DTS/patches and build scripts in the device repository | Included under `kernel/` and `scripts/` |
| Add `devices/samsung-herolight/device.toml` to `ztos-devices` | Draft in `registry/`; separate PR pending |
| Use `origin = "native"` and `[source.native]` | Included in the draft |
| Start at `untested` | Included; no boot claim |
| Advance to `boots` only with ztMETRO, display and touch | Hardware evidence pending |
| Submit to the reviewed device list | Pending a public, useful device repository |
| Leave out `PUSH-SIMPLE.bat` | Excluded and guarded by `scripts/check.sh` |
| Commit installer source rather than minified bundles | No installer carried over; source required before one returns |
| Do not direct users to an external hosted flasher | No installer links or flashing instructions |
| Remove nonexistent release links | None present; no release claimed |
| Fix contradictory rootfs settings | Registry uses `userdata`; no `/dev/sda25` or competing root argument |
| Remove unused Android `BoardConfig.mk`/`device.mk` | Excluded |
| Provide a photo or boot log for review | Pending real hardware; compile logs are not substituted |

## Engineering corrections made during migration

- Replaced the from-scratch guessed DTS approach with Ivaylo Ivanov's sourced
  Exynos 8890/Herolte patch series on a fixed Linux 6.17 base.
- Selected uniLoader's existing Herolte target rather than the old direct
  `Image.gz` + appended-DTB script.
- Limited initial CPU bring-up to the A53 cluster, matching the M1 erratum note.
- Kept internal UFS, native display, touch, modem and power claims out of the
  initial milestone.
- Disabled USB mass storage in the bring-up configuration; debugging must not
  expose EFS or other block devices.
- Added reproducible source hashes, a patch series file, static checks and CI.

## Evidence still needed before hardware status promotion

1. A reproducible full build on a clean checkout.
2. W8 reference-image/PIT audit and documented packaging.
3. Mainline kernel boot log from the physical W8.
4. USB or other persistent debugging evidence.
5. ztMETRO photo/log with display and actual touch input.
6. Repeatable recovery path and reviewed installation source.

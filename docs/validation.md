# Compile validation

Validated on **2026-12-11** with Arm GNU 14.2.Rel1, pristine Linux 6.17 and the
pinned uniLoader commit. This records host-side compile evidence only.

Commands exercised:

```sh
bash scripts/check.sh
bash scripts/build-bringup.sh dtb
bash scripts/build-bringup.sh all
```

Results:

- All 23 imported patches applied to pristine Linux 6.17 in `series` order.
- The local UART Kconfig patch passed `git apply --check` and applied after the
  imported series.
- All 56 requested fragment settings matched the final `.config`; the build now
  fails if `olddefconfig` silently changes one.
- `SERIAL_SAMSUNG_UARTS=6`, `TYPEC=y` and `PHY_EXYNOS5_USBDRD=y` were explicitly
  verified. USB configfs mass storage remained disabled.
- The device-layer installer passed a scratch-root copy test.
- The kernel, Herolte DTB and Herolte uniLoader target linked successfully.

Final local artifact hashes:

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `Image` | 41,355,776 | `f1552c969caf4b11a33ead844f49cfb113e84c3ea60288e0d52f2fce57344186` |
| `exynos8890-herolte.dtb` | 32,196 | `e56d6f6018f14e1a46376bdc9e268794348e9e3a7cc595dac08a462337758cb1` |
| `uniLoader` | 41,445,800 | `23735a8570f2e4aefef43a556a589888c2e6ede62fe1cbdc7c763d8136ae6cf7` |
| `uniLoader.gz` | 14,874,166 | `b71649b5fddc16d4d79ed72234a0007aa837d2911c8ea95aec61df8d84fd0b46` |
| `herolte-bringup.config` | 312,396 | `142e300a496cebfd42fec4c03b056f12f6a15e2603cd975fe28734fb53fc1358` |

uniLoader's linker reports that `uniLoader.o` has a LOAD segment with RWX
permissions. That upstream warning is retained in the build log and is not
hidden or treated as a hardware-validation result.

The uniLoader compile uses an empty gzip ramdisk solely as a development input.
These artifacts contain no ztOS initramfs, rootfs or validated Samsung package.
They are **not a release**, must not be flashed as one, and do not change the
`untested` registry status. A physical W8 boot log and ztMETRO/display/touch
photo remain required for `boots`.

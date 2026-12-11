# Herolight hardware facts and open questions

## Target

- Phone: Samsung Galaxy S7, **SM-G930W8** (Canada, Exynos).
- ztOS port name: **herolight**.
- Upstream device-family codename: **herolte**.
- Downstream Canadian variant identifier: **heroltebmc**, selected when the
  downstream init code detects `G930W8`.
- SoC: Exynos 8890; four Mongoose M1, four Cortex-A53, Mali-T880 MP12.
- RAM: 4 GB in two physical address ranges.
- Internal storage: UFS 2.0. External storage: microSD/MMC.

References:

- <https://github.com/8890q/android_device_samsung_herolte/blob/lineage-18.1/init/init_herolte.cpp>
- <https://github.com/8890q/android_device_samsung_universal8890-common/blob/lineage-18.1/BoardConfigCommon.mk>
- <https://github.com/8890q/android_kernel_samsung_universal8890>

## Downstream boot reference

The common LineageOS 18.1 configuration specifies:

```text
BOARD_KERNEL_BASE             0x10000000
BOARD_KERNEL_PAGESIZE         2048
BOARD_KERNEL_IMAGE_NAME       Image
BOARD_KERNEL_SEPARATED_DT     true
kernel offset                 0x00008000
ramdisk offset                0x01000000
tags offset                   0x00000100
```

It also notes that the bootloader ignores the Android boot-image command line.
These are reference values, not authorization to flash every Herolte variant.
Confirm them against the W8's known-good images.

The downstream fstab discovers partitions beneath:

```text
/dev/block/platform/155a0000.ufs/by-name/
```

Use partition names such as `BOOT`, `RECOVERY` and `USERDATA`; do not copy the
S9's fixed `/dev/sda25` root setting.

## Memory and CPU corrections

The old Herolight scaffold reversed the CPU IDs and described only 3 GB while
claiming 4 GB. The real downstream layout maps Mongoose M1 at IDs `0x0`–`0x3`
and Cortex-A53 at `0x100`–`0x103`, with memory banks at `0x80000000` and the
high bank at `0x880000000`.

The September 2025 mainline patch intentionally exposes only A53 cores because
Mongoose M1 has a TLB-conflict erratum. It also sets the architectural timer
frequency to 26 MHz because stock S-Boot does not initialize `CNTFRQ_EL0`.

<https://lkml.iu.edu/2509.1/05748.html>

## Power, display and touch

Real downstream S7 sources describe S2MPS16, S2MPB02, MAX77838 and MAX77854
power-related components. They do not support the old scaffold's MAX77705
assumption. Display sources reference S6E3HA3/S6E3HF4 rather than S6E3FA3.
Downstream trees contain multiple touch variants, including STM FTS and Samsung
Sec TS; the W8's exact revision must be identified from its stock DTB and logs.

The initial mainline Herolte DTS uses a `samsung,s6sa552` touch compatible and
S2MPS16/MAX77838 power compatibles. Linux 6.17 has no matching drivers for those
compatibles. Do not translate their presence into a working-status claim.

## Mainline boundary

The 2025 Herolte patch provides simple-framebuffer, GPIO keys, MMC and USB
peripheral-mode descriptions. Simple framebuffer is a bootloader handoff, not a
native DECON/DSI driver. MMC is not internal UFS. Panfrost support in the kernel
configuration does not prove GPU operation.

Open W8 questions:

1. Exact panel and touch controller for the physical revision.
2. Stock DTB selection and memory reservations.
3. Wi-Fi chipset, PCIe requirements and firmware files.
4. BOOT/RECOVERY partition sizes and Samsung DTBH layout from the W8 itself.
5. Verified EFS/CPEFS backup procedure that never publishes their contents.
6. USB gadget controller/UDC name after the proposed USB driver probes.

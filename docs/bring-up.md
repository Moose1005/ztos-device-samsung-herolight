# Bring-up order

This is a development plan, not an installation guide. Do not flash the current
compile-tested artifacts as if they were a ztOS release.

## 0. Preserve evidence

Keep the old `Moose1005/ztOS` Herolight branch as historical reference. Do not
rebase it over upstream or copy its repository-replacing layout into this port.

Before modifying the phone, collect without publishing sensitive contents:

- Exact model, bootloader revision and hardware revision.
- Known-good stock BOOT and RECOVERY images.
- PIT/partition names and sizes.
- Stock DTB selection, panel/touch identity and kernel logs.
- Verified offline EFS/CPEFS and full-stock backups.

Never write SBOOT, PARAM, EFS, CPEFS, RADIO or the partition table during
initial bring-up. S-Boot is stored software; Download mode is not guaranteed
if it is corrupted.

## 1. Reproduce known-good downstream packaging

Use Samsung/LineageOS Herolte sources as a register, DTB and packaging
reference. Rebuild a known-good downstream image before changing the boot path.
This establishes that the phone, tools and reference images are understood.
Downstream Linux 3.18 is a hardware reference, not the final base for current
Arch/systemd userspace.

## 2. Minimal mainline payload

Build this repository against pristine Linux 6.17 plus the sourced patch stack.
Boot through uniLoader with only the A53 cluster, correct memory, GIC, timers,
PSCI/reboot and a RAM-based debug initramfs. Keep native display, internal UFS,
Wi-Fi, modem and other peripherals out of the success criterion.

Evidence required: console/ramoops log, kernel version, visible four-core CPU
map, clean reboot and a recorded exact source/config hash.

## 3. Debug and storage

Add USB peripheral networking and/or ACM with persistent logs. Do not expose
block devices, EFS or CPEFS through the debug gadget. Bring up microSD/MMC first;
a RAM or microSD root avoids experimenting on USERDATA. Internal UFS is a later,
separate milestone.

## 4. ztMETRO milestone

Start with simple-framebuffer. Identify and implement the actual W8 touch
controller; the initial S6SA552 compatible alone is not a driver. Only after
ztMETRO, display and touch work should the registry status move from `untested`
to `boots`, with a photo and boot log.

## 5. Native hardware

Add Panfrost, native DECON/DSI/panel, UFS, regulators, charger/fuel gauge,
thermal management, CPU clusters/frequency scaling, Wi-Fi, Bluetooth, audio,
sensors and modem in separate reviewable changes. Each needs its own test and
recorded result. Do not copy S9 power or sleep policy into this device.

## 6. Release engineering

Only after repeatable installation and recovery should the port acquire a
reviewable installer, release workflow and downloadable images. Installer source
must be committed. No opaque externally hosted phone flasher and no release
links before a release exists.

# Exynos 8890 / Herolte patches

These 23 patches reconstruct Ivaylo Ivanov's public September 14, 2025 work,
including the Exynos 8890 clock driver, pinctrl, chipid/PMU, USBDRD, related
bindings, and initial Exynos 8890/Galaxy S7 device trees.

The fixed base is pristine **Linux 6.17.0**. Every imported patch has its
original LKML source URL in a `Source:` header. `series` is the tested
application order. Maintainer addresses masked by LKML's HTML presentation were
restored to their public identities; no functional hunk was changed by that
metadata repair.

Patch 24 is a separate local integration change, marked with `Origin:` rather
than an invented upstream source. It gives `SERIAL_SAMSUNG_UARTS` a Kconfig
prompt so the Herolte value of six survives `olddefconfig`; the default remains
four for other machines.

These are imported development patches, not a claim that the whole series was
merged into Torvalds' tree or tested on SM-G930W8. Preserve their individual
copyright and license notices when modifying or redistributing them.

Start with the series cover letter:
<https://lkml.iu.edu/2509.1/05751.html>

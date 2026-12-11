#!/bin/bash
# Minimal ztOS device layer for Samsung Galaxy S7 (samsung-herolight).
# Run by ztOS's installer with $R (target root), $DEVSRC (this device-layer
# directory), and step (build progress). Keep unsupported hardware absent from
# the ztOSIAL manifest until real drivers and device-specific backends exist.
set -euo pipefail

: "${R:?target root is required}"
: "${DEVSRC:?device-layer source directory is required}"

step "adding the Samsung Galaxy S7 (herolight) device layer"

install -d "$R/vendor/ztos"
cp -a "$DEVSRC/vendor/ztos/." "$R/vendor/ztos/"
cp -a "$DEVSRC/overlay/." "$R/"
chown -R 0:0 "$R/vendor" "$R/etc/ztos"

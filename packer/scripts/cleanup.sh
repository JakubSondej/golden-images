#!/usr/bin/env bash
# Removes build-only tools from the image
set -euo pipefail

BUILD_DIR=/var/tmp/build
export DEBIAN_FRONTEND=noninteractive

comm -13 "$BUILD_DIR/packages.before" "$BUILD_DIR/packages.after" |
  xargs -r apt-get -y purge
apt-get clean
rm -rf "$BUILD_DIR" /home/packer/ansible /root/.ansible

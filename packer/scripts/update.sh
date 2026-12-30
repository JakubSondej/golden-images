#!/usr/bin/env bash
set -euo pipefail

# Exit code 2 means "finished with recoverable errors"
cloud-init status --wait || [ $? -eq 2 ]

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get -y -o Dpkg::Options::="--force-confold" dist-upgrade
apt-get -y autoremove
apt-get clean

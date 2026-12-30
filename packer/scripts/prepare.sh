#!/usr/bin/env bash
# Installs build-only tools: Ansible, the CIS role and OpenSCAP with its content
set -euo pipefail

BUILD_DIR=/var/tmp/build
SSG_VERSION=0.1.83
SSG_SHA256=eb796748935c89ad56d9a6f3cfc7fd64d5fdb566791c6bcbfdc4461c7c2ab3b5

export DEBIAN_FRONTEND=noninteractive LC_ALL=C.UTF-8
mkdir -p "$BUILD_DIR"

# Remember what was installed before, cleanup.sh removes only the difference
dpkg-query -W -f='${binary:Package}\n' | sort >"$BUILD_DIR/packages.before"
apt-get update
apt-get -y install ansible-core git openscap-scanner
dpkg-query -W -f='${binary:Package}\n' | sort >"$BUILD_DIR/packages.after"

cd /home/packer/ansible
ansible-galaxy role install -r requirements.yml -p "$BUILD_DIR/roles"
ansible-galaxy collection install -r requirements.yml -p "$BUILD_DIR/collections"

name="scap-security-guide-$SSG_VERSION"
curl -fsSL -o "$BUILD_DIR/$name.tar.gz" \
  "https://github.com/ComplianceAsCode/content/releases/download/v$SSG_VERSION/$name.tar.gz"
echo "$SSG_SHA256  $BUILD_DIR/$name.tar.gz" | sha256sum -c -
tar -xzf "$BUILD_DIR/$name.tar.gz" -C "$BUILD_DIR" --wildcards --no-anchored ssg-ubuntu2404-ds.xml
find "$BUILD_DIR" -name ssg-ubuntu2404-ds.xml -exec mv {} "$BUILD_DIR/ds.xml" \;
rm "$BUILD_DIR/$name.tar.gz"
test -s "$BUILD_DIR/ds.xml"

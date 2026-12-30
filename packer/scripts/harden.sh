#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C.UTF-8
export ANSIBLE_ROLES_PATH=/var/tmp/build/roles
export ANSIBLE_COLLECTIONS_PATH=/var/tmp/build/collections

cd /home/packer/ansible
ansible-playbook -i localhost, --tags level1-server playbook.yml

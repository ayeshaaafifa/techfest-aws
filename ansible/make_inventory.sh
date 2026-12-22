#!/bin/bash
# Terraform outputs se inventory.ini banata hai
set -e
cd "$(dirname "$0")"

ips=$(terraform -chdir=../terraform output -json server_public_ips |
  python3 -c 'import json,sys; print("\n".join(json.load(sys.stdin)))')

{
  echo "[web]"
  echo "$ips"
  echo
  echo "[web:vars]"
  echo "ansible_user=ubuntu"
  echo "ansible_ssh_private_key_file=~/.ssh/techfest"
} > inventory.ini

cat inventory.ini

#!/bin/bash
# Run from the repository root. Only dummy data is needed.
set -euo pipefail

deploy_dir=$(mktemp -d)
trap 'rm -rf "$deploy_dir"' EXIT
manifest="$deploy_dir/combined.yaml"
for file in ssh_client_key ssh_client_key.pub ssh_known_hosts ssh_nadir_key ssh_nadir_key.pub nadir_config; do
  echo "test-$file" > "$deploy_dir/$file"
done

# Both a new manifest and a previously world-readable one must be private.
umask 000
for run in first rebuild; do
  if [[ $run == rebuild ]]; then
    chmod 0644 "$manifest"
    echo "updated-address" > "$deploy_dir/nadir_config"
  fi
  bash build_env_manifest.sh prod "$deploy_dir"
  [[ $(LC_ALL=C ls -ld "$manifest") == -rw-------* ]]
  grep -q 'test-ssh_client_key' "$manifest"
done
grep -q 'updated-address' "$manifest"

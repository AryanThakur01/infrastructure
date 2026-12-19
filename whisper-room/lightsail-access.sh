#!/usr/bin/env bash
# Fetches Lightsail's short-lived SSH login for an instance and writes it to a folder:
#   key, key-cert.pub   the temporary key and its certificate
#   known_hosts         the instance's real host keys, so SSH verifies the server instead of trusting it blindly
#   target              user@ip
#   inventory.ini       an Ansible inventory using all of the above
# Usage: lightsail-access.sh <instance-name> <folder>   (needs AWS credentials; region ap-south-1)
set -euo pipefail

INSTANCE="$1"
WORKDIR="$2"
REGION="ap-south-1"

mkdir -p "$WORKDIR"
chmod 700 "$WORKDIR"

# One call: the key, certificate, address and host keys belong together.
aws lightsail get-instance-access-details \
  --region "$REGION" \
  --instance-name "$INSTANCE" \
  --protocol ssh \
  --output json > "$WORKDIR/access.json"

python3 - "$WORKDIR" <<'PY'
import json, os, sys

workdir = sys.argv[1]
path = lambda name: os.path.join(workdir, name)
details = json.load(open(path("access.json")))["accessDetails"]

with open(path("key"), "w") as key:
    key.write(details["privateKey"])
os.chmod(path("key"), 0o600)

with open(path("key-cert.pub"), "w") as cert:
    cert.write(details["certKey"])

ip = details["ipAddress"]
with open(path("known_hosts"), "w") as known:
    for host_key in details["hostKeys"]:
        known.write(f'{ip} {host_key["algorithm"]} {host_key["publicKey"]}\n')

with open(path("target"), "w") as target:
    target.write(f'{details["username"]}@{ip}')

ssh_args = " ".join([
    f"-o CertificateFile={path('key-cert.pub')}",
    f"-o UserKnownHostsFile={path('known_hosts')}",
    "-o StrictHostKeyChecking=yes",
    "-o IdentitiesOnly=yes",
])
with open(path("inventory.ini"), "w") as inventory:
    inventory.write("[relay]\n")
    inventory.write(
        f'relay ansible_host={ip} ansible_user={details["username"]} '
        f'ansible_ssh_private_key_file={path("key")} ansible_ssh_common_args="{ssh_args}"\n'
    )
PY

# The raw answer holds the private key; the files above are all that's needed.
rm -f "$WORKDIR/access.json"

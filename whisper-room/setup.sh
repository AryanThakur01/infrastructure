#!/usr/bin/env bash
set -e

source "$(dirname "$0")/check-aws-context.sh"

# State lives in the same encrypted, versioned bucket as the other projects (created by them).
ENVIRONMENTS=("staging" "prod")

terraform init

# Terraform Environments Setup
for ENV in "${ENVIRONMENTS[@]}"; do
  if ! terraform workspace list | grep -q "$ENV"; then
    terraform workspace new "$ENV"
  else
    echo "Workspace '$ENV' already exists. Skipping creation."
  fi
done

terraform workspace list

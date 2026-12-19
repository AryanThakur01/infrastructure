#!/usr/bin/env bash
set -e

source "$(dirname "$0")/check-aws-context.sh"

ENV="$1"
COMMAND="$2"

SUPPORTED_ENVS=("staging" "prod") # created in setup.sh
if [[ ! " ${SUPPORTED_ENVS[@]} " =~ " ${ENV} " ]]; then
  echo "Unsupported environment: $ENV"
  echo "Supported environments are: ${SUPPORTED_ENVS[*]}"
  exit 1
fi

if [ "$COMMAND" == "tfworkspace" ]; then
  # Command for planning Terraform changes
  terraform workspace select "$ENV"
  exit 0
elif [ "$COMMAND" == "tfplan" ]; then
  # Command for planning Terraform changes
  terraform workspace select "$ENV"
  terraform plan -var-file="environments/terraform/$ENV.tfvars"
  exit 0

elif [ "$COMMAND" == "tfapply" ]; then
  # Command for applying Terraform changes
  terraform workspace select "$ENV"
  terraform apply -var-file="environments/terraform/$ENV.tfvars"
  exit 0

elif [ "$COMMAND" == "ssh" ] || [ "$COMMAND" == "ansible" ]; then
  # Both use Lightsail's short-lived key and certificate: no SSH key of your own needed.
  PROJECT=$(sed -n 's/^project_name *= *"\(.*\)".*/\1/p' "environments/terraform/$ENV.tfvars")
  INSTANCE="${PROJECT}-relay"
  WORKDIR=$(mktemp -d)
  trap 'rm -rf "$WORKDIR"' EXIT
  "$(dirname "$0")/lightsail-access.sh" "$INSTANCE" "$WORKDIR"

  if [ "$COMMAND" == "ssh" ]; then
    echo "Connecting to $INSTANCE..."
    ssh -i "$WORKDIR/key" \
      -o CertificateFile="$WORKDIR/key-cert.pub" \
      -o UserKnownHostsFile="$WORKDIR/known_hosts" \
      -o StrictHostKeyChecking=yes \
      -o IdentitiesOnly=yes \
      "$(cat "$WORKDIR/target")"
    exit 0
  fi

  # Runs a playbook from ansible/ against the relay, e.g. ./run.sh prod ansible site.yml [--check --diff]
  PLAYBOOK="$3"
  if [ -z "$PLAYBOOK" ]; then
    echo "Usage: ./run.sh $ENV ansible <playbook.yml> [ansible-playbook options]"
    exit 1
  fi
  export ANSIBLE_CONFIG="$(dirname "$0")/ansible/ansible.cfg"
  ansible-galaxy collection install -r "$(dirname "$0")/ansible/requirements.yml" > /dev/null
  ansible-playbook \
    -i "$WORKDIR/inventory.ini" \
    -e "@$(dirname "$0")/ansible/vars/$ENV.yml" \
    "$(dirname "$0")/ansible/$PLAYBOOK" \
    "${@:4}"
  exit 0

fi

echo "Unknown command: $COMMAND"
echo "Commands: tfworkspace, tfplan, tfapply, ssh, ansible"
exit 1

#!/bin/sh
# Runs once, as root, on the instance's first boot (Lightsail user data).
# Lightsail runs it inside its own /bin/sh (dash) script, so it must be plain POSIX sh: no bash options.
# Everything else (swap, updates, the app) is Ansible's job: ansible/site.yml.
set -eu

# Your own SSH key for the "ubuntu" user, if you gave one; Lightsail's temporary keys work either way.
%{ if ssh_public_key != "" ~}
install -d -m 700 -o ubuntu -g ubuntu /home/ubuntu/.ssh
echo "${ssh_public_key}" >> /home/ubuntu/.ssh/authorized_keys
chown ubuntu:ubuntu /home/ubuntu/.ssh/authorized_keys
chmod 600 /home/ubuntu/.ssh/authorized_keys
%{ endif ~}

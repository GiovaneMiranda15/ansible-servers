#!/bin/bash

# setup.sh - Helper script to provision the Ubuntu VM

echo "Starting VM Provisioning..."

INVENTORY="inventory/hosts.ini"
PLAYBOOK="playbooks/setup_server.yml"

if [ ! -f "$INVENTORY" ]; then
    echo "Error: Inventory file $INVENTORY not found."
    exit 1
fi

if [ ! -f "$PLAYBOOK" ]; then
    echo "Error: Playbook file $PLAYBOOK not found."
    exit 1
fi

# Check if ansible and sshpass are installed
if ! command -v ansible-playbook &> /dev/null || ! command -v sshpass &> /dev/null; then
    echo "Ansible or sshpass not found. Installing dependencies..."
    sudo apt update && sudo apt install -y ansible sshpass
    ansible-galaxy collection install community.docker
fi

# Run the playbook
ansible-playbook -i "$INVENTORY" "$PLAYBOOK" "$@"

echo "Provisioning complete!"
echo "Next Step: To link databases and start replication, run:"
echo "ansible-playbook -i inventory/hosts.ini playbooks/setup_replication.yml"


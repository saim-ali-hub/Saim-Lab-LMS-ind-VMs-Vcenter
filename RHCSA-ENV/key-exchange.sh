#!/bin/bash

set -e

VALIDATOR_KEY='ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC74hlITx1nnA9t72DtEy+IQPEE4zy3IfEhvS/iCyIYC5IW31kvYml3m8AFCTCipx7WiJHhnaHnbwKNUGGenVjY5ICno/VWjT4XNT8T+P/bUYNHv51zacf6VGf11OOIk09ob3D8ssGourR1XdzivvSBlB40Aj7KOJ5yZ/G+8FUuzGa2bj2twUITU/DANlJDGUD+dc5KxVLIKZAMgDWJZeKtVKRhztfjGwDOvORqWc8MIooJi4V4eGfdDEkai6PlCLhGKUlieztRjfT77YZpQvsPAlW+GY55uOJqTWCewYlhTvVpYDWmwdzKgVZxRUnA5G7WevHgXNCL/Vb1vslbwcVrCQ5bkrJmR5krBKurQUfwfXnwPLpxew9OTCeWuOZ9FAZt0upNNcBMiao1XOnvzqGs/BXfrfytCA+022Y4XN30T5/qCeqNJPeV+3sNNCOSB9ccjxgrpVBaEi4ciVu9Ukfi4SKYFBu3DcFMJle/oi0IhvRqLdifVeWIq0BHylTru5c= validator@platform.linoop.local'

echo
echo "=========================================="
echo "LINOOP Setup Starts now ......."
echo "=========================================="
echo

read -p "Enter your VPN/ldap username: " USER_NAME
USER_NAME=$(echo "$USER_NAME" | xargs)

if [[ ! "$USER_NAME" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    echo "Error: Invalid username."
    exit 1
fi

read -p "Enter your machine IP address: " MACHINE_IPV4
MACHINE_IPV4=$(echo "$MACHINE_IPV4" | xargs)

if [[ ! "$MACHINE_IPV4" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
    echo "Error: Invalid IP address."
    exit 1
fi

REMOTE="$USER_NAME@$MACHINE_IPV4"

echo
echo "Connecting to $REMOTE..."
echo "Enter your STUDENT VM password when prompted."
echo

ssh \
    -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null \
    "$REMOTE" \
    "mkdir -p ~/.ssh &&
     chmod 700 ~/.ssh &&
     touch ~/.ssh/authorized_keys &&
     chmod 600 ~/.ssh/authorized_keys &&
     grep -Fqx '$VALIDATOR_KEY' ~/.ssh/authorized_keys ||
     echo '$VALIDATOR_KEY' >> ~/.ssh/authorized_keys"

echo
echo "=========================================="
echo " LINOOP Set completed successfully."
echo "=========================================="
echo
echo

exit 0
# ===========================================================================


#!/bin/bash

set -e

# Root check
if [[ "$EUID" -ne 0 ]]; then
    echo "Please run as root"
    exit 1
fi

WRAPPER="$(readlink -f "$0")"
TMP="/tmp/.setup_rh_machine_ex200.sh"
TARGET="/root/.setup_rh_machine_ex200.sh"

trap 'rm -f "$TMP" "$TARGET" "$WRAPPER"' EXIT

echo
echo "==============================================="
echo " LINOOP RHCSA EX200 - 2026 Environment Set Starting..."
echo "==============================================="
echo

# Download original setup script
scp linoop@10.90.0.203:/usr/local/bin/.setup_rh_machine_ex200.sh "$TMP"

mv -f "$TMP" "$TARGET"
chmod 700 "$TARGET"

# Load functions into current shell
source "$TARGET"

while true; do

    echo
    echo "==============================================="
    echo " LINOOP RHCSA EX200 - Environment Preparation"
    echo "==============================================="
    echo "1) General configurations"
    echo "2) Configure LVM, Swap and Storage"
    echo "3) Cleanup containers"
    echo "4) Change root password, prepare repositories and reset network"
    echo "all) Run all configurations"
    echo "q) Quit"
    echo

    read -rp "Enter choice (1, 2, 3, 4, all, q): " code

    case "$code" in

        1)
            prepare_users
            prepare_autofs
            prepare_webserver
            prepare_chrony
            prepare_cron
            prepare_file_tasks
            prepare_packages
            prepare_password_policy
            prepare_permissions
            ;;

        2)
            configure_LVM_SWAP
            prepare_storage
            ;;

        3)
            cleanup_containers
            ;;

        4)
            prepare_repositories
            changing_rootpw
            reset_network
                
            
            read -rp "Reboot system now? (y/n): " ans
            [[ "$ans" =~ ^[Yy]$ ]] && reboot
            ;;
 
        all)
            prepare_users
            prepare_autofs
            prepare_webserver
            prepare_chrony
            prepare_cron
            prepare_file_tasks
            prepare_packages
            prepare_password_policy
            prepare_permissions

            configure_LVM_SWAP
            prepare_storage

            cleanup_containers || true

            prepare_repositories
            changing_rootpw
            reset_network

            read -rp "Reboot system now? (y/n): " ans
            [[ "$ans" =~ ^[Yy]$ ]] && reboot
            ;;

        q|Q|exit)
            echo "Exiting..."
            exit 0
            ;;

   *)
    echo "Invalid option"
    continue
    ;;

    esac

    #echo
    #read -rp "Reboot system now? (y/n): " ans

    #if [[ "$ans" =~ ^[Yy]$ ]]; then
    #   shutdown -r +1
    #   exit 0
    #fi
done


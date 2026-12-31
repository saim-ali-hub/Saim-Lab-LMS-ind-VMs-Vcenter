#!/bin/bash
# ============================================================
# LINOOP RHCSA EX200 - 2026 ENVIRONMENT PREP
# ============================================================
set -e

if [[ "$EUID" -ne 0 ]]; then
    echo "ERROR: This script must be executed as root."
    exit 1
fi

echo
echo "======================================================"
echo " LINOOP RHCSA EX200 - 2026 Exam Environment Prep Starts now"
echo "======================================================"

# ------------------------------------------------------------
# TASK 1 - Prepare Users and Groups
# ------------------------------------------------------------

prepare_users() {

    echo "RUNNING TASK 1 - Preparing Users and Groups"

    # Remove users students must create themselves.
    for user in alies max bob sarah natasha harry; do
        crontab -r -u "$user" &>/dev/null || true
        if id "$user" &>/dev/null; then
            userdel -r "$user" &>/dev/null || true
        fi

    done

     # Remove previous admins group.
    for g in developers admins; do
        groupdel "$g" &>/dev/null || true
    done

    sed -i '/^%developers/d' /etc/sudoers || true
    sed -i '/^%admins/d' /etc/sudoers || true    
    visudo -c &>/dev/null || true

    # Remove previous sudo configuration.
    rm -f /etc/sudoers.d/admins
    rm -f /etc/sudoers.d/developers

  # Users required for examination
    USERS=(
        natasha
        harry
        linda
        kevin
        paradise
    )

    # Create missing users without overwriting existing accounts
    for user in "${USERS[@]}"; do
        id "$user" &>/dev/null || useradd "$user"
        
    done
    
    echo "redhat" | passwd --stdin linda
    echo "redhat" | passwd --stdin paradise

    # Groups required for examination
    for group in developers admins; do
        getent group "$group" >/dev/null || groupadd "$group"
    done

    # Prepare developer group members.
    for user in tom robert; do
        id "$user" &>/dev/null || useradd -m "$user"
        usermod -aG developers "$user"
    done

    echo "Users and groups prepared."
}

# ------------------------------------------------------------
# TASK 2 - Prepare Autofs Environment
# ------------------------------------------------------------

prepare_autofs() {

    echo "RUNNING TASK 2 - Preparing Autofs"
    systemctl disable --now autofs &>/dev/null || true

   # Remove previous NFS automount configuration.
    if mountpoint -q /rhome/user1; then
        umount /rhome/user1 || true
    fi
    rm -f /etc/auto.master /etc/auto.misc 2>/dev/null || true
    dnf remove -y autofs &>/dev/null || true
   
    # Adding users for autofs
    for user in user1 user2 user3; do
      id "$user" &>/dev/null && userdel -r "$user" &>/dev/null || true
   done

    useradd -u 4001 -M -b /rhome user1 &>/dev/null || true
    useradd -u 4002 -M -b /rhome user2 &>/dev/null || true
    useradd -u 4003 -M -b /rhome user3 &>/dev/null || true

    echo "Autofs environment prepared."
}

# -----------------------------------------------------------------------------
# TASK 3 - Prepare HTTPD SELinux Troubleshooting Exercise
# ------------------------------------------------------------------------------
prepare_webserver() {

    echo "RUNNING TASK 3 - Preparing HTTPD Troubleshooting"

    dnf install -y httpd policycoreutils-python-utils &>/dev/null

    # Stop HTTPD before changing configuration.
    systemctl disable --now httpd &>/dev/null || true

    # Remove existing Listen directives from HTTPD configuration.
    find /etc/httpd -type f -name "*.conf" \
        -exec sed -i \
        '/^[[:space:]]*Listen[[:space:]]/d' {} \;

    # HTTPD must listen only on port 83.
    echo "Listen 83" >> /etc/httpd/conf/httpd.conf

    # Create examination web content.
    mkdir -p /var/www/html

    cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>RHCSA Preparation</title>
</head>
<body>
    <h1>I am Enjoying RHCSA Preparation</h1>
</body>
</html>
EOF
    chmod 644 /var/www/html/index.html

    # Remove local SELinux port customization for TCP 83.
    # This ensures port 83 is not assigned as an HTTP port.
    if semanage port -l -C 2>/dev/null | \
        awk '$0 ~ /(^|[[:space:],-])83([[:space:],-]|$)/ {found=1}
             END {exit !found}'; then

        semanage port -d -t http_port_t -p tcp 83 &>/dev/null || true

    fi

    # Ensure SELinux is enforcing.
    if [[ "$(getenforce)" == "Permissive" ]]; then
        setenforce 1
    fi

    if [[ "$(getenforce)" == "Disabled" ]]; then

        sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
   echo "SELinux will become enforcing after reboot."
    setenforce 1
    fi
    systemctl restart httpd &>/dev/null || true

    # Enable firewalld.
    systemctl enable --now firewalld

    # Remove TCP 83 from firewalld.
    firewall-cmd --remove-port=83/tcp --permanent &>/dev/null || true

    # Reload firewall configuration.
    firewall-cmd --reload

    # Leave HTTPD stopped for the examination.
    systemctl stop httpd &>/dev/null || true
    systemctl disable httpd &>/dev/null || true

    echo "HTTPD troubleshooting environment prepared."
}

# ------------------------------------------------------------
# TASK 4 - Prepare Chrony
# ------------------------------------------------------------
prepare_chrony() {

    echo "RUNNING TASK 4 - Preparing Chrony"

    # Remove previous NTP server configuration.
    if [[ -f /etc/chrony.conf ]]; then
    sed -i '/^[[:space:]]*server[[:space:]]/d' /etc/chrony.conf
    fi

    systemctl disable --now chronyd &>/dev/null || true
    dnf remove -y chrony &>/dev/null || true

    echo "Chrony prepared."
}

# ------------------------------------------------------------
# TASK 5 - Prepare Cron Environment
# ------------------------------------------------------------
prepare_cron() {

    echo "RUNNING TASK 5 - Preparing Cron"

    systemctl enable crond --now &>/dev/null

    # Remove previous examination cron jobs.
    for user in bob harry; do
        crontab -r -u "$user" &>/dev/null || true
    done

    # Remove existing restrictions.
    rm -f /etc/cron.allow
    rm -f /etc/cron.deny

    echo "Cron environment prepared."
}

# ------------------------------------------------------------
# TASK 6 - Prepare File and Directory Exercises
# ------------------------------------------------------------
prepare_file_tasks() {

    echo "RUNNING TASK 6 - Preparing File Exercises"
    rm -rf \
        /tmp/new_dir \
        /root/myfiles \
        /find/largefiles \
        /var/tmp/linda \
        /var/tmp/fstab \
        /var/tmp/sshd_output \
        /var/tmp/string_output \
        /root/dev_script.sh \
        /tmp/dev_dir \
        /tmp/new_file \
        /tmp/archive.tar \
        /tmp/archive.tar.bz2 \
        /root/test.tar.gz \
        /tmp/myscript \
        /tmp/myresearch \
        /tmp/mysearch \
        /usr/myresearch \
        /developers \
        /tmp/setgid_files \
        /tmp/log_msg \
        /tmp/ssh-data \
        /opt/myactions \
        /opt/myplans \
        /opt/web \
        /opt/programs \
        /root/test.tar.gz \
        

    mkdir -p \
        /tmp/new_dir \
        /root/myfiles \
        /find/largefiles \
        /var/tmp/linda

    echo "File exercises prepared."
}

# ----------------------------------------------------------------------
# TASK 7 - Prepare Package and Performance Exercises
# ----------------------------------------------------------------------
prepare_packages() {

    echo "RUNNING TASK 7 - Preparing Package Exercises"

    # Ensure tuned service is installed and running.
    systemctl enable tuned --now &>/dev/null || true

    # Remove the existing active tuning profile.
    tuned-adm off &>/dev/null || true
    
    # Remove bzip2
    dnf remove bzip2 -y &>/dev/null || true

    # Remove Group Package
    dnf group remove -y "RPM Development Tools" &>/dev/null || true

    # Students must select the recommended profile.
    echo "Package and tuning exercises prepared."
}


# ------------------------------------------------------------
# TASK 8 - Prepare Container Environments
# ------------------------------------------------------------
cleanup_containers() {

    echo "RUNNING TASK 8 - Preparing Podman Environments"

    # Ensure users exist
    id linda &>/dev/null || useradd -m linda
    id paradise &>/dev/null || useradd -m paradise

    echo "linda:redhat" | chpasswd
    echo "paradise:redhat" | chpasswd

    # --------------------------------------------------------
    # CLEANUP LINDA CONTAINER ENVIRONMENT
    # --------------------------------------------------------

    echo "Cleaning linda container environment..."

    LUID=$(id -u linda)

    loginctl enable-linger linda || true

    if [ -S "/run/user/$LUID/bus" ]; then

        sudo -u linda \
        XDG_RUNTIME_DIR=/run/user/$LUID \
        DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$LUID/bus \
        bash -c '
            systemctl --user stop container-myweb.service 2>/dev/null || true
            systemctl --user disable container-myweb.service 2>/dev/null || true

            rm -f ~/.config/systemd/user/container-myweb.service

            systemctl --user daemon-reload 2>/dev/null || true
        '
    fi

    sudo -u linda podman rm -f myweb 2>/dev/null || true
    sudo -u linda podman rmi webimage 2>/dev/null || true
    sudo -u linda podman volume prune -f 2>/dev/null || true
    sudo -u linda podman logout registry.redhat.io 2>/dev/null || true

    rm -rf /opt/myactions /opt/myplans
    rm -rf /home/linda/.config/systemd
    rm -rf /home/linda/Containerfile
    rm -rf /hom/linda/Containerfile.1

    loginctl disable-linger linda || true

    # --------------------------------------------------------
    # CLEANUP PARADISE CONTAINER ENVIRONMENT
    # --------------------------------------------------------

    echo "Cleaning paradise container environment..."

    PUID=$(id -u paradise)

    loginctl enable-linger paradise || true

    if [ -S "/run/user/$PUID/bus" ]; then

        sudo -u paradise \
        XDG_RUNTIME_DIR=/run/user/$PUID \
        DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$PUID/bus \
        bash -c '
            systemctl --user stop container-myweb1.service 2>/dev/null || true
            systemctl --user disable container-myweb1.service 2>/dev/null || true

            rm -f ~/.config/systemd/user/container-myweb1.service

            systemctl --user daemon-reload 2>/dev/null || true
        '
    fi

    sudo -u paradise podman rm -f myweb1 2>/dev/null || true
    sudo -u paradise podman rmi new_webimage 2>/dev/null || true
    sudo -u paradise podman volume prune -f 2>/dev/null || true
    sudo -u paradise podman logout registry.redhat.io 2>/dev/null || true

    rm -rf /opt/web /opt/programs
    rm -rf /home/paradise/.config/systemd
    rm -rf /home/paradise/Containerfile_new
    rm -rf /hom/paradise/Containerfile_new.1

    loginctl disable-linger paradise || true

    echo "Task 8 container environment cleanup completed."
}


# ------------------------------------------------------------
# TASK 9 - Remove LVM and Swap from /dev/sdb
# ------------------------------------------------------------
configure_LVM_SWAP() {

    echo "RUNNING TASK 9 - Unset LVM and Swap"

    DISK="/dev/sdb"

    if [[ ! -b "$DISK" ]]; then
        echo "WARNING: $DISK not found. Skipping cleanup."
        return 0
    fi

    # Safety check: ensure /dev/sdb does not contain root filesystem.
    ROOT_SOURCE=$(findmnt -n -o SOURCE /)

    if lsblk -s -nrpo NAME "$ROOT_SOURCE" 2>/dev/null | grep -Fxq "$DISK"; then
        echo "ERROR: $DISK contains the root filesystem. Aborting."
        return 1
    fi

    # Disable active swap devices backed by /dev/sdb.
    while read -r SWAP_DEVICE; do

        [[ -z "$SWAP_DEVICE" ]] && continue

        if lsblk -s -nrpo NAME "$SWAP_DEVICE" 2>/dev/null | grep -Fxq "$DISK"; then
            echo "Disabling swap: $SWAP_DEVICE"
            swapoff "$SWAP_DEVICE"
        fi

    done < <(swapon --noheadings --raw | awk '{print $1}')

    # Unmount filesystems backed by /dev/sdb.
    while read -r DEVICE; do

        [[ -z "$DEVICE" ]] && continue

        while read -r MOUNTPOINT; do

            [[ -z "$MOUNTPOINT" ]] && continue

            echo "Unmounting $MOUNTPOINT"
            umount "$MOUNTPOINT"

        done < <(findmnt -rn -S "$DEVICE" -o TARGET)

    done < <(lsblk -nrpo NAME "$DISK")

    # Discover all volume groups using /dev/sdb.
    declare -A VGS=()

    while read -r PV VG; do

        [[ -z "$PV" || -z "$VG" ]] && continue

        if [[ "$PV" == "$DISK" || "$PV" == "$DISK"[0-9]* ]]; then
            VGS["$VG"]=1
        fi

    done < <(pvs --noheadings -o pv_name,vg_name 2>/dev/null)

    # Remove discovered volume groups.
    for VG in "${!VGS[@]}"; do

        echo "Cleaning Volume Group: $VG"

        # Ensure the VG does not contain PVs from another disk.
        while read -r PV; do

            [[ -z "$PV" ]] && continue

            if [[ "$PV" != "$DISK" && "$PV" != "$DISK"[0-9]* ]]; then
                echo "ERROR: $VG also uses another disk ($PV)."
                echo "Skipping VG removal for safety."
                return 1
            fi

        done < <(pvs --noheadings -o pv_name --select "vg_name=$VG" 2>/dev/null)

        # Deactivate the VG.
        vgchange -an "$VG"

        # Remove all logical volumes.
        while read -r LV; do

            [[ -z "$LV" ]] && continue

            lvremove -fy "$LV"

        done < <(lvs --noheadings -o lv_path "$VG" 2>/dev/null)

        # Remove the volume group.
        vgremove -fy "$VG"

    done

    # Remove physical volume signatures from /dev/sdb.
    while read -r PV VG; do

        [[ -z "$PV" ]] && continue

        if [[ "$PV" == "$DISK" || "$PV" == "$DISK"[0-9]* ]]; then
            pvremove -ffy "$PV"
        fi

    done < <(pvs --noheadings -o pv_name,vg_name 2>/dev/null)

    # Remove old /app1 and /app2 mount entries.
    sed -i '\|/app1|d; \|/app2|d' /etc/fstab

    echo "LVM and Swap cleanup completed."

}

# ------------------------------------------------------------
# TASK 10 - Completely Wipe /dev/sdb
# ------------------------------------------------------------
prepare_storage() {

    echo "RUNNING TASK 10 - Preparing Storage"

    DISK="/dev/sdb"

    if [[ ! -b "$DISK" ]]; then
        echo "ERROR: $DISK does not exist."
        exit 1
    fi

    # Safety check: never wipe the disk containing the root filesystem.
    ROOT_SOURCE=$(findmnt -n -o SOURCE /)

    if lsblk -s -nrpo NAME "$ROOT_SOURCE" 2>/dev/null | grep -Fxq "$DISK"; then
       echo "ERROR: $DISK contains the root filesystem."
       return 1
    fi

    if [[ "$ROOT_DISK" == "$DISK" ]]; then
        echo "ERROR: $DISK contains the root filesystem."
        exit 1
    fi

    echo "Preparing $DISK for examination..."
    
        # Remove stale device-mapper entries backed by /dev/sdb.
    echo "Checking for active device-mapper entries..."

    while read -r DM_NAME; do

        [[ -z "$DM_NAME" ]] && continue

        DM_PATH="/dev/mapper/$DM_NAME"

        [[ -b "$DM_PATH" ]] || continue

        # Only remove mappings backed by /dev/sdb.
        if lsblk -s -nrpo NAME "$DM_PATH" 2>/dev/null | grep -Fxq "$DISK"; then

            echo "Removing stale mapping: $DM_NAME"

            if ! dmsetup remove "$DM_NAME"; then
                echo "ERROR: Unable to remove $DM_NAME."
                echo "The mapping may still be in use."
                return 1
            fi

        fi

    done < <(dmsetup info -c --noheadings -o name 2>/dev/null)

    udevadm settle    

    # Find all existing partitions.
    PARTITIONS=$(lsblk -lnpo NAME,TYPE "$DISK" | awk '$2 == "part" {print $1}')

    for PART in $PARTITIONS; do

        # Unmount existing filesystems.
        while read -r MOUNTPOINT; do

            [[ -z "$MOUNTPOINT" ]] && continue

            umount "$MOUNTPOINT" || {
                echo "ERROR: Unable to unmount $MOUNTPOINT"
                exit 1
            }

        done < <(findmnt -rn -S "$PART" -o TARGET)

        # Disable swap if active.
        if swapon --noheadings --raw | awk '{print $1}' | grep -Fxq "$PART"; then
            swapoff "$PART"
        fi

        # Remove old filesystem and LVM signatures.
        wipefs -af "$PART"

    done

    # Remove signatures from the complete disk.
    wipefs -af "$DISK"

    # Remove GPT and MBR partition tables.
    sgdisk --zap-all "$DISK"

    # Clear the beginning of the disk.
    dd if=/dev/zero of="$DISK" \
        bs=1M count=10 conv=fsync status=none

    # Remove old device signatures from kernel.
    udevadm settle

    if lsblk -nrpo NAME "$DISK" | grep -q "^${DISK}[0-9]"; then
        echo "ERROR: Old partitions are still visible in the kernel."
        echo "A reboot may be required."
        return 1
    fi

    echo "Disk $DISK has been wiped successfully."
    echo
    echo "Final disk verification:"

    lsblk "$DISK"
}

# ------------------------------------------------------------
# TASK 11 - Reset Password Aging Defaults
# ------------------------------------------------------------

prepare_password_policy() {

    echo "RUNNING TASK 11 - Preparing Password Policies"

    # Restore a non-restrictive initial default.
    # Students will configure the 90-day requirement.
    sed -i \
        's/^[[:space:]]*PASS_MAX_DAYS.*/PASS_MAX_DAYS   99999/' \
        /etc/login.defs

    echo "Password policy prepared."
}

# ------------------------------------------------------------
# TASK 12 - Prepare ACL and Permission Exercises
# ------------------------------------------------------------

prepare_permissions() {

    echo "RUNNING TASK 12 - Preparing Permission Exercises"

    rm -f /var/tmp/fstab

    rm -rf /tmp/developers

    # Ensure developers group exists.
    getent group developers >/dev/null || groupadd developers

    # Remove old sudo configuration.
    rm -f /etc/sudoers.d/admins

    echo "Permission exercises prepared."
}

# ------------------------------------------------------------
# TASK 13 - Reset Network Configuration to DHCP
# ------------------------------------------------------------

reset_network() {

    echo "RUNNING TASK 13 - Resetting Network Configuration"

    for DEV in ens192 ens224; do

        if ! nmcli device status | awk '{print $1}' | grep -qx "$DEV"; then
            continue
        fi

        CON=$(nmcli -g GENERAL.CONNECTION device show "$DEV" 2>/dev/null || true)

        if [[ -z "$CON" || "$CON" == "--" ]]; then
            echo "No active connection found for $DEV"
            continue
        fi

        echo "Resetting $DEV using connection: $CON"

        nmcli connection modify "$CON" \
            ipv4.method auto \
            ipv4.addresses "" \
            ipv4.gateway "" \
            ipv4.dns "" \
            ipv4.routes "" \
            ipv4.ignore-auto-dns no

        # Activate DHCP configuration.
        nmcli connection up "$CON" ifname "$DEV"

    done

    echo "Network configuration reset completed."
}

# ------------------------------------------------------------
# TASK 14 - Prepare Repository Environment
# ------------------------------------------------------------
prepare_repositories() {

    echo "RUNNING TASK 14 - Preparing Repositories"

    # Remove previously configured custom repositories.
    find /etc/yum.repos.d/  -maxdepth 1  -type f  -name "*.repo" -not -name "redhat.repo" -delete

    dnf clean all &>/dev/null || true

    echo "Repository configuration cleaned."
}

# -----------------------------------------------
# TASK 15 – Changing root Password
# -----------------------------------------------
changing_rootpw() {
   
    echo "RUNNING TASK 15 - Preparing Root password"
    echo 'root:complex_abc_1245*abc!!!!!' | chpasswd || true
}

echo
echo "================================================"
echo " LINOOP RHCSA EX200 – 2026 Environment ready"
echo "================================================"



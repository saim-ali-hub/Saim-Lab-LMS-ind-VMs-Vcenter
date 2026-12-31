#!/bin/bash

STUDENT_NAME="$1"
STUDENT_IP="$2"
LAB_NUMBER="$3"

VALIDATOR="/var/www/private_data/lab/validator-2026.sh"
SSH_KEY="/home/validator/.ssh/id_rsa"
REMOTE_VALIDATOR="/tmp/linoop-validator-${LAB_NUMBER}-$$.sh"

if [ -z "$STUDENT_NAME" ] || [ -z "$STUDENT_IP" ] || [ -z "$LAB_NUMBER" ]; then
    echo "Invalid validation request."
    exit 1
fi

echo "Sit tight. Validation of your $LAB_NUMBER is in process. Good luck....."

# Copy validator to student's VM
scp \
    -i "$SSH_KEY" \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR \
    "$VALIDATOR" \
    "$STUDENT_NAME@$STUDENT_IP:$REMOTE_VALIDATOR"

if [ $? -ne 0 ]; then
    exit 1
fi

# Always attempt remote cleanup when this script exits
cleanup() {
    ssh \
        -i "$SSH_KEY" \
        -o BatchMode=yes \
        -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null \
        -o LogLevel=ERROR \
        "$STUDENT_NAME@$STUDENT_IP" \
        "rm -f '$REMOTE_VALIDATOR'" \
        >/dev/null 2>&1
}

trap cleanup EXIT

# Run validator on student's VM
ssh \
    -i "$SSH_KEY" \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR \
    "$STUDENT_NAME@$STUDENT_IP" \
    "export STUDENT_NAME='$STUDENT_NAME';
     export STUDENT_IP='$STUDENT_IP';
     export LAB_NUMBER='$LAB_NUMBER';

     trap 'rm -f \"$REMOTE_VALIDATOR\"' EXIT;

     source '$REMOTE_VALIDATOR';

     case \"\$LAB_NUMBER\" in
        lab201) validate_lab201_commands_sysinfo ;;
        lab202) validate_lab202_linuxfs_navigation_fsmgt ;;
        lab203) validate_lab203_command_navigation ;;
        lab204) validate_lab204_review_navigation ;;
        lab205) validate_lab205_file_permissions ;;
        lab206) validate_lab206_file_permissionsII ;;
        lab207) validate_lab207_ownership_group_management ;;
        lab208) validate_lab208_linux_file_links ;;
        lab209) validate_lab209_linux_admin_onboarding ;;
        lab210) validate_lab210_tar_backup_management ;;
        lab211) validate_lab211_production_portal_mgt ;;
        lab212) validate_lab212_find_grep ;;
        lab213) validate_lab213_vim_editor ;;
        lab214) validate_lab214_morning_incident ;;
        lab215) validate_lab215_process_management ;;
        lab216) validate_lab216_advanced_process_management ;;
        lab217) validate_lab217_service_management ;; 
        lab218) validate_lab218_advanced_service_management ;;
        lab219) validate_lab219_user_management ;;
        lab220) validate_lab220_advanced_user_management ;;
        lab221) validate_lab221_package_management ;;
        lab222) validate_lab222_advanced_package_management ;;
        lab223) validate_lab223_apache_configuration ;;
        lab224) validate_lab224_static_ip_nmtui ;;
        lab225) validate_lab225_static_ip_nmcli ;;
        lab226) validate_lab226_ssh_scp ;;
        lab227) validate_lab227_ssh_scp ;;
        lab228) validate_lab228_gdisk ;;
        lab229) validate_lab229_lvm ;;
        lab230) validate_lab230 ;;
        lab231) validate_lab231 ;;
        lab232) validate_lab232 ;;
        lab233) validate_lab233_lvm ;;
        lab234) validate_lab234_nfs ;;
        lab235) validate_lab235_assessment ;;
        lab236) validate_lab236_assessment ;;
        lab301) validate_lab301_gitlab_remoterepo ;;
        lab302) validate_lab302_gitlab_localrepo ;;
        lab303) validate_lab303_gitlab_branching ;;
        lab304) validate_lab304_gitlab_diff_fetch_merge_pull ;;
        lab401) validate_lab401_ansible_adhoc ;;
        lab402) validate_lab402_ansible_adhoc ;;
        lab403) validate_lab403_ansible_multitasking ;;
        lab404) validate_lab404_ansible_variables_tags ;;
        lab405) validate_lab405_ansible_nfs_server_client ;;
        lab406) validate_lab406_ansible_handlers_notify ;;
        lab407) validate_lab407_ansible_roles ;;
        lab501) validate_lab501_docker_images_containers ;;
        lab502) validate_lab502_docker_volumes_bind_mounts ;;
        lab503) validate_lab503_custom_docker_images ;;
        lab504) validate_lab504_docker_networking ;;
        lab601) validate_lab601_RHCSA ;;
        lab602) validate_lab602_RHCSA ;;
        lab603) validate_lab603_RHCSA ;;
        lab604) validate_lab604_RHCSA ;;
    
        *) echo 'Invalid lab'; exit 1 ;;
     esac"

exit $?


#!/usr/bin/env bash

set -u

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load Modules
source "$BASE_DIR/modules/validation.sh"
source "$BASE_DIR/modules/ip_config.sh"
source "$BASE_DIR/modules/interface.sh"
source "$BASE_DIR/modules/connection.sh"
source "$BASE_DIR/modules/network_config.sh"
source "$BASE_DIR/modules/connectivity.sh"
source "$BASE_DIR/modules/logging.sh"

# Check Dependencies
check_dependencies() {

    local tool

    for tool in nmcli ip ping awk getent date; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            echo "ERROR: $tool is not installed."
            exit 1
        fi
    done
}

# NetworkManager Command
nm() {

    if [[ "$EUID" -eq 0 ]]; then
        nmcli "$@"

    elif command -v sudo >/dev/null 2>&1; then
        sudo nmcli "$@"

    else
        echo "ERROR: Run as root or install sudo."
        return 1
    fi
}

# Pause Screen
pause_screen() {

    echo
    read -r -p "Press Enter to return to menu..." _
}

# Execute and Log Operations
run_action() {

    local function_name="$1"
    local action_name="$2"

    if "$function_name"; then
        log_message "SUCCESS" "$action_name completed"
    else
        log_message "ERROR" "$action_name failed"
    fi
}

# Main Menu
main_menu() {

    local choice

    while true; do

        clear

        echo "================================================"
        echo " LINUX NETWORK DIAGNOSTIC & CONFIGURATION TOOL"
        echo "================================================"

        echo " 1. Check IP address"
        echo " 2. Check network interfaces"
        echo " 3. Display NetworkManager devices"
        echo " 4. Display active connections"
        echo " 5. Create static IP connection"
        echo " 6. Display saved connection list"
        echo " 7. Activate a connection"
        echo " 8. Deactivate a connection"
        echo " 9. Modify a connection"
        echo "10. Create DHCP connection"
        echo "11. Ping a custom IP address"
        echo "12. Check internet connectivity"
        echo "13. Check default gateway"
        echo "14. Check DNS resolution"
        echo "15. Exit"

        echo "================================================"

        read -r -p "Select an option: " choice

        echo

        case "$choice" in

            1) run_action check_ip_address "IP Check"; pause_screen ;;

            2) run_action check_interfaces "Interface Check"; pause_screen ;;

            3) run_action display_devices "Device Check"; pause_screen ;;

            4) run_action display_active_connections "Active Connection Check"; pause_screen ;;

            5) run_action create_static_connection "Static IP Creation"; pause_screen ;;

            6) run_action display_connection_list "Connection List"; pause_screen ;;

            7) run_action activate_connection "Connection Activation"; pause_screen ;;

            8) run_action deactivate_connection "Connection Deactivation"; pause_screen ;;

            9) run_action modify_connection "Connection Modification"; pause_screen ;;

            10) run_action create_dhcp_connection "DHCP Creation"; pause_screen ;;

            11) run_action ping_custom_ip "Custom Ping Test"; pause_screen ;;

            12) run_action check_internet "Internet Connectivity Test"; pause_screen ;;

            13) run_action check_gateway "Gateway Check"; pause_screen ;;

            14) run_action check_dns "DNS Resolution Test"; pause_screen ;;

            15)
                echo "Exiting Tool. Goodbye!"
                log_message "INFO" "Tool Exited"
                break
                ;;

            *)
                echo "Invalid choice."
                log_message "WARNING" "Invalid menu choice"
                pause_screen
                ;;
        esac
    done
}

# Start Application
check_dependencies

log_message "INFO" "Network Diagnostic Tool Started"

main_menu


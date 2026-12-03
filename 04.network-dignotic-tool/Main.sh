#!/usr/bin/env bash
# Linux Network Diagnostic & Configuration Tool
# Bash + ip + ping + NetworkManager (nmcli)

set -u

pause_screen() {
    echo
    read -r -p "Press Enter to return to the menu..." _
}

check_dependencies() {
    if ! command -v nmcli >/dev/null 2>&1; then
        echo "ERROR: nmcli is not installed."
        echo "Install/enable NetworkManager for your Linux distribution."
        exit 1
    fi
    if ! command -v ip >/dev/null 2>&1; then
        echo "ERROR: The ip command is missing (usually provided by iproute2)."
        exit 1
    fi
    for tool in ping awk getent; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            echo "ERROR: Required command '$tool' is missing."
            exit 1
        fi
    done
}

# Run NetworkManager commands with administrator privileges.
nm() {
    if [[ "$EUID" -eq 0 ]]; then
        nmcli "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo nmcli "$@"
    else
        echo "ERROR: Run this tool as root or install sudo."
        return 1
    fi
}

valid_ipv4() {
    local address="$1"
    [[ "$address" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
    awk -F. '{
        for (i=1; i<=4; i++) {
            if ($i < 0 || $i > 255 || $i !~ /^[0-9]+$/) exit 1
        }
    }' <<< "$address"
}

valid_ipv4_cidr() {
    local value="$1" address prefix
    [[ "$value" == */* ]] || return 1
    address="${value%/*}"
    prefix="${value#*/}"
    valid_ipv4 "$address" || return 1
    [[ "$prefix" =~ ^[0-9]{1,2}$ ]] || return 1
    (( prefix >= 0 && prefix <= 32 ))
}

check_ip_address() {
    echo "===== IP ADDRESS CONFIGURATION ====="
    ip -brief address
    echo
    echo "Detailed output:"
    ip address
}

check_interfaces() {
    echo "===== NETWORK INTERFACES ====="
    ip -brief link
    echo
    echo "Interface details:"
    ip link
}

display_devices() {
    echo "===== NETWORKMANAGER DEVICES ====="
    nm device status
}

display_active_connections() {
    echo "===== ACTIVE NETWORK CONNECTIONS ====="
    nm connection show --active
}

display_connection_list() {
    echo "===== SAVED CONNECTION PROFILES ====="
    nm connection show
}

create_static_connection() {
    local name device address gateway dns

    echo "===== CREATE STATIC IPv4 CONNECTION ====="
    read -r -p "Connection profile name: " name
    read -r -p "Network device (example: ens33): " device
    read -r -p "Static IP/CIDR (example: 192.168.1.50/24): " address
    read -r -p "Gateway IP (blank if not required): " gateway
    read -r -p "DNS server IP (blank if not required): " dns

    if [[ -z "$name" || -z "$device" ]]; then
        echo "Profile name and device are required."
        return
    fi
    if ! valid_ipv4_cidr "$address"; then
        echo "Invalid IPv4/CIDR address."
        return
    fi
    if [[ -n "$gateway" ]] && ! valid_ipv4 "$gateway"; then
        echo "Invalid gateway IPv4 address."
        return
    fi
    if [[ -n "$dns" ]] && ! valid_ipv4 "$dns"; then
        echo "Invalid DNS IPv4 address."
        return
    fi

    echo "Creating static connection profile..."
    if nm connection add type ethernet ifname "$device" con-name "$name" \
        ipv4.method manual ipv4.addresses "$address" connection.autoconnect yes; then
        [[ -n "$gateway" ]] && nm connection modify "$name" ipv4.gateway "$gateway"
        [[ -n "$dns" ]] && nm connection modify "$name" ipv4.dns "$dns"
        echo "Profile created. Activate it from menu option 7."
    else
        echo "Could not create profile. Check the name/device and permissions."
    fi
}

create_dhcp_connection() {
    local name device

    echo "===== CREATE DHCP CONNECTION ====="
    read -r -p "Connection profile name: " name
    read -r -p "Network device (example: ens33): " device

    if [[ -z "$name" || -z "$device" ]]; then
        echo "Profile name and device are required."
        return
    fi

    if nm connection add type ethernet ifname "$device" con-name "$name" \
        ipv4.method auto connection.autoconnect yes; then
        echo "DHCP profile created. Activate it from menu option 7."
    else
        echo "Could not create profile. Check the name/device and permissions."
    fi
}

activate_connection() {
    local name
    echo "===== ACTIVATE CONNECTION PROFILE ====="
    nm connection show
    read -r -p "Enter exact connection profile name: " name
    [[ -n "$name" ]] && nm connection up "$name"
}

deactivate_connection() {
    local name
    echo "===== DEACTIVATE CONNECTION ====="
    nm connection show --active
    echo "Warning: deactivating may disconnect your network or SSH session."
    read -r -p "Enter exact connection profile name: " name
    [[ -n "$name" ]] && nm connection down "$name"
}

modify_connection() {
    local name option property value

    echo "===== MODIFY CONNECTION PROFILE ====="
    nm connection show
    read -r -p "Enter exact profile name: " name
    [[ -z "$name" ]] && { echo "Profile name is required."; return; }

    echo
    echo "Choose property to modify:"
    echo "1. IPv4 method (auto/manual)"
    echo "2. IPv4 address with CIDR"
    echo "3. Gateway"
    echo "4. DNS server"
    echo "5. Autoconnect (yes/no)"
    read -r -p "Choice: " option

    case "$option" in
        1)
            property="ipv4.method"
            read -r -p "Enter auto or manual: " value
            [[ "$value" == "auto" || "$value" == "manual" ]] || {
                echo "Invalid method."; return;
            }
            ;;
        2)
            property="ipv4.addresses"
            read -r -p "Enter IPv4/CIDR: " value
            valid_ipv4_cidr "$value" || { echo "Invalid IPv4/CIDR."; return; }
            ;;
        3)
            property="ipv4.gateway"
            read -r -p "Enter gateway IPv4: " value
            valid_ipv4 "$value" || { echo "Invalid gateway."; return; }
            ;;
        4)
            property="ipv4.dns"
            read -r -p "Enter DNS IPv4: " value
            valid_ipv4 "$value" || { echo "Invalid DNS address."; return; }
            ;;
        5)
            property="connection.autoconnect"
            read -r -p "Enter yes or no: " value
            [[ "$value" == "yes" || "$value" == "no" ]] || {
                echo "Enter yes or no."; return;
            }
            ;;
        *)
            echo "Invalid option."
            return
            ;;
    esac

    nm connection modify "$name" "$property" "$value"
    echo "Modification command completed. Re-activate the profile if needed."
}

ping_custom_ip() {
    local target
    echo "===== PING CUSTOM IPv4 ADDRESS ====="
    read -r -p "Enter target IPv4 address: " target
    valid_ipv4 "$target" || { echo "Invalid IPv4 address."; return; }

    echo "Pinging $target (4 packets)..."
    ping -c 4 -W 2 "$target"
}

check_internet() {
    echo "===== INTERNET CONNECTIVITY TEST ====="
    if ping -c 4 -W 2 8.8.8.8; then
        echo "IP connectivity test succeeded (ICMP reply received)."
    else
        echo "No ping reply. ICMP may be blocked; this alone does not prove internet is down."
    fi
}

check_gateway() {
    local gateway
    echo "===== DEFAULT GATEWAY CHECK ====="
    gateway="$(ip route | awk '$1=="default" {print $3; exit}')"
    if [[ -z "$gateway" ]]; then
        echo "No default gateway found in the routing table."
        return
    fi
    echo "Default gateway: $gateway"
    ping -c 3 -W 2 "$gateway"
}

check_dns() {
    echo "===== DNS RESOLUTION CHECK ====="
    if getent ahosts google.com; then
        echo "DNS lookup succeeded."
    else
        echo "DNS lookup failed."
    fi
}

main_menu() {
    while true; do
        clear
        echo "================================================"
        echo " LINUX NETWORK DIAGNOSTIC & CONFIGURATION TOOL"
        echo "================================================"
        echo " 1. Check IP address"
        echo " 2. Check network interfaces"
        echo " 3. Display NetworkManager devices"
        echo " 4. Display active network connections"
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
            1) check_ip_address; pause_screen ;;
            2) check_interfaces; pause_screen ;;
            3) display_devices; pause_screen ;;
            4) display_active_connections; pause_screen ;;
            5) create_static_connection; pause_screen ;;
            6) display_connection_list; pause_screen ;;
            7) activate_connection; pause_screen ;;
            8) deactivate_connection; pause_screen ;;
            9) modify_connection; pause_screen ;;
            10) create_dhcp_connection; pause_screen ;;
            11) ping_custom_ip; pause_screen ;;
            12) check_internet; pause_screen ;;
            13) check_gateway; pause_screen ;;
            14) check_dns; pause_screen ;;
            15) echo "Exiting tool. Goodbye!"; break ;;
            *) echo "Invalid choice."; pause_screen ;;
        esac
    done
}
check_dependencies
main_menu

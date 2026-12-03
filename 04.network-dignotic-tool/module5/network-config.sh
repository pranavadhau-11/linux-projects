
#!/usr/bin/env bash

create_static_connection() {

    local name device address gateway dns

    echo "===== CREATE STATIC IPv4 CONNECTION ====="

    read -r -p "Connection profile name: " name
    read -r -p "Network device (example: ens33): " device
    read -r -p "Static IP/CIDR: " address
    read -r -p "Gateway IP (blank if not required): " gateway
    read -r -p "DNS server IP (blank if not required): " dns

    if [[ -z "$name" || -z "$device" ]]; then
        echo "Profile name and device are required."
        return 1
    fi

    if ! valid_ipv4_cidr "$address"; then
        echo "Invalid IPv4/CIDR address."
        return 1
    fi

    if [[ -n "$gateway" ]] && ! valid_ipv4 "$gateway"; then
        echo "Invalid gateway IPv4 address."
        return 1
    fi

    if [[ -n "$dns" ]] && ! valid_ipv4 "$dns"; then
        echo "Invalid DNS IPv4 address."
        return 1
    fi

    if nm connection add type ethernet ifname "$device" \
        con-name "$name" \
        ipv4.method manual \
        ipv4.addresses "$address" \
        connection.autoconnect yes; then

        if [[ -n "$gateway" ]]; then
            nm connection modify "$name" ipv4.gateway "$gateway" || return 1
        fi

        if [[ -n "$dns" ]]; then
            nm connection modify "$name" ipv4.dns "$dns" || return 1
        fi

        echo "Static connection profile created."
        echo "Activate using menu option 7."

    else
        echo "Could not create static profile."
        return 1
    fi
}

create_dhcp_connection() {

    local name device

    echo "===== CREATE DHCP CONNECTION ====="

    read -r -p "Connection profile name: " name
    read -r -p "Network device: " device

    if [[ -z "$name" || -z "$device" ]]; then
        echo "Profile name and device are required."
        return 1
    fi

    if nm connection add type ethernet ifname "$device" \
        con-name "$name" \
        ipv4.method auto \
        connection.autoconnect yes; then

        echo "DHCP connection profile created."

    else
        echo "Could not create DHCP profile."
        return 1
    fi
}

modify_connection() {

    local name option property value

    echo "===== MODIFY CONNECTION PROFILE ====="

    nm connection show

    read -r -p "Enter exact profile name: " name

    [[ -z "$name" ]] && {
        echo "Profile name is required."
        return 1
    }

    echo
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
                echo "Invalid method."
                return 1
            }
            ;;

        2)
            property="ipv4.addresses"
            read -r -p "Enter IPv4/CIDR: " value

            valid_ipv4_cidr "$value" || {
                echo "Invalid IPv4/CIDR."
                return 1
            }
            ;;

        3)
            property="ipv4.gateway"
            read -r -p "Enter gateway IPv4: " value

            valid_ipv4 "$value" || {
                echo "Invalid gateway."
                return 1
            }
            ;;

        4)
            property="ipv4.dns"
            read -r -p "Enter DNS IPv4: " value

            valid_ipv4 "$value" || {
                echo "Invalid DNS address."
                return 1
            }
            ;;

        5)
            property="connection.autoconnect"
            read -r -p "Enter yes or no: " value

            [[ "$value" == "yes" || "$value" == "no" ]] || {
                echo "Enter yes or no."
                return 1
            }
            ;;

        *)
            echo "Invalid option."
            return 1
            ;;
    esac

    if nm connection modify "$name" "$property" "$value"; then
        echo "Connection modified successfully."
    else
        echo "Connection modification failed."
        return 1
    fi
}


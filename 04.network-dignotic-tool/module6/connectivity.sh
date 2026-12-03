
#!/usr/bin/env bash

ping_custom_ip() {

    local target

    echo "===== PING CUSTOM IPv4 ADDRESS ====="

    read -r -p "Enter target IPv4 address: " target

    valid_ipv4 "$target" || {
        echo "Invalid IPv4 address."
        return 1
    }

    echo "Pinging $target (4 packets)..."

    ping -c 4 -W 2 "$target"
}

check_internet() {

    echo "===== INTERNET CONNECTIVITY TEST ====="

    if ping -c 4 -W 2 8.8.8.8; then
        echo "IP connectivity test succeeded."
    else
        echo "No ping reply. ICMP may be blocked."
    fi
}

check_gateway() {

    local gateway

    echo "===== DEFAULT GATEWAY CHECK ====="

    gateway="$(ip route | awk '$1=="default" {print $3; exit}')"

    if [[ -z "$gateway" ]]; then
        echo "No default gateway found."
        return 1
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
        return 1
    fi
}


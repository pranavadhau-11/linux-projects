
#!/usr/bin/env bash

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


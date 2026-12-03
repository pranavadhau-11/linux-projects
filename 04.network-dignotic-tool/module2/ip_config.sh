
#!/usr/bin/env bash

check_ip_address() {

    echo "===== IP ADDRESS CONFIGURATION ====="

    ip -brief address

    echo
    echo "Detailed output:"

    ip address
}


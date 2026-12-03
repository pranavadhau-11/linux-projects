
#!/usr/bin/env bash

display_active_connections() {

    echo "===== ACTIVE NETWORK CONNECTIONS ====="

    nm connection show --active
}

display_connection_list() {

    echo "===== SAVED CONNECTION PROFILES ====="

    nm connection show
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

    echo "Warning: This may disconnect your network or SSH session."

    read -r -p "Enter exact connection profile name: " name

    [[ -n "$name" ]] && nm connection down "$name"
}


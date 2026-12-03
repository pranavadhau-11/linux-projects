
#!/usr/bin/env bash

valid_ipv4() {
    local address="$1"

    [[ "$address" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1

    awk -F. '{
        for (i=1; i<=4; i++) {
            if ($i < 0 || $i > 255 || $i !~ /^[0-9]+$/)
                exit 1
        }
    }' <<< "$address"
}

valid_ipv4_cidr() {
    local value="$1"
    local address prefix

    [[ "$value" == */* ]] || return 1

    address="${value%/*}"
    prefix="${value#*/}"

    valid_ipv4 "$address" || return 1

    [[ "$prefix" =~ ^[0-9]{1,2}$ ]] || return 1

    (( prefix >= 0 && prefix <= 32 ))
}


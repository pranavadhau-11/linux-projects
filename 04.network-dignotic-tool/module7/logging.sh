
#!/usr/bin/env bash

LOG_FILE="$BASE_DIR/logs/network-diagnostic.log"

log_message() {

    local level="$1"
    local message="$2"
    local timestamp

    timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

    echo "[$timestamp] [$level] $message" >> "$LOG_FILE"
}


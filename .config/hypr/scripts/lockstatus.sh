#!/bin/bash

cpu_usage() {
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    idle_before=$((idle + iowait))
    total_before=$((user + nice + system + idle + iowait + irq + softirq + steal))
    sleep 0.1
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    idle_after=$((idle + iowait))
    total_after=$((user + nice + system + idle + iowait + irq + softirq + steal))
    total_delta=$((total_after - total_before))
    idle_delta=$((idle_after - idle_before))
    [[ "$total_delta" -gt 0 ]] && printf '%s%%' $((100 * (total_delta - idle_delta) / total_delta))
}

gpu_usage() {
    if command -v rocm-smi >/dev/null 2>&1; then
        rocm-smi --showuse --csv 2>/dev/null |
            awk -F, 'NR > 1 {
                gsub(/[[:space:]]/, "", $2)
                if ($2 ~ /^[0-9]+$/ && !found) {
                    printf "%s%%", $2
                    found = 1
                }
            } END { if (!found) printf "--" }'
        return
    fi

    for busy_path in /sys/class/drm/card*/device/gpu_busy_percent; do
        if [[ -r "$busy_path" ]]; then
            printf '%s%%' "$(<"$busy_path")"
            return
        fi
    done

    printf '%s' '--'
}

format_network_rate() {
    LC_ALL=C awk -v bytes_per_second="$1" 'BEGIN {
        if (bytes_per_second >= 1048576) {
            printf "%.1f MiB/s", bytes_per_second / 1048576
        } else if (bytes_per_second >= 1024) {
            printf "%.1f KiB/s", bytes_per_second / 1024
        } else {
            printf "%d B/s", bytes_per_second
        }
    }'
}

network_traffic() {
    local device sys_class_net stats_dir rx_bytes tx_bytes now
    local state_file state_dir lock_fd previous_device previous_rx previous_tx previous_time
    local elapsed_ns rx_rate=0 tx_rate=0
    sys_class_net=${LOCKSTATUS_SYS_CLASS_NET:-/sys/class/net}
    device=${LOCKSTATUS_NETWORK_DEVICE:-$(ip -o route get 1.1.1.1 2>/dev/null |
        awk '{ for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit } }')}

    if [[ -z "$device" ]]; then
        printf 'NET --'
        return
    fi

    stats_dir="$sys_class_net/$device/statistics"
    if [[ ! -r "$stats_dir/rx_bytes" || ! -r "$stats_dir/tx_bytes" ]]; then
        printf 'NET --'
        return
    fi

    rx_bytes=$(<"$stats_dir/rx_bytes")
    tx_bytes=$(<"$stats_dir/tx_bytes")
    if [[ ! "$rx_bytes" =~ ^[0-9]+$ || ! "$tx_bytes" =~ ^[0-9]+$ ]]; then
        printf 'NET --'
        return
    fi

    state_file=${LOCKSTATUS_NETWORK_STATE_FILE:-${XDG_RUNTIME_DIR:-/run/user/$UID}/hyprlock-network-$UID.state}
    state_dir=${state_file%/*}
    [[ "$state_dir" != "$state_file" ]] || state_dir=.
    if ! mkdir -p "$state_dir"; then
        printf 'NET --'
        return
    fi
    exec {lock_fd}>"$state_file.lock" || {
        printf 'NET --'
        return
    }
    if ! flock -x "$lock_fd"; then
        printf 'NET --'
        return
    fi

    now=$(date +%s%N 2>/dev/null)
    if [[ ! "$now" =~ ^[0-9]+$ ]]; then
        printf 'NET --'
        return
    fi

    if [[ -r "$state_file" ]]; then
        read -r previous_device previous_rx previous_tx previous_time < "$state_file"
        if [[ "$previous_device" == "$device" &&
            "$previous_rx" =~ ^[0-9]+$ && "$previous_tx" =~ ^[0-9]+$ &&
            "$previous_time" =~ ^[0-9]+$ && "$rx_bytes" -ge "$previous_rx" &&
            "$tx_bytes" -ge "$previous_tx" ]]; then
            elapsed_ns=$((now - previous_time))
            if (( elapsed_ns > 0 && elapsed_ns <= 5000000000 )); then
                rx_rate=$(awk -v bytes="$((rx_bytes - previous_rx))" -v elapsed="$elapsed_ns" \
                    'BEGIN { printf "%.0f", bytes * 1000000000 / elapsed }')
                tx_rate=$(awk -v bytes="$((tx_bytes - previous_tx))" -v elapsed="$elapsed_ns" \
                    'BEGIN { printf "%.0f", bytes * 1000000000 / elapsed }')
            fi
        fi
    fi

    printf '%s %s %s %s\n' "$device" "$rx_bytes" "$tx_bytes" "$now" > "$state_file"
    printf '󰈀 ↓ %s ↑ %s' \
        "$(format_network_rate "$rx_rate")" \
        "$(format_network_rate "$tx_rate")"
}

case "$1" in
    cpu)
        printf '󰻠 CPU %s' "$(cpu_usage)"
        ;;
    gpu)
        printf '󰢮 GPU %s' "$(gpu_usage)"
        ;;
    memory)
        memory=$(awk '/MemTotal:/ { total = $2 } /MemAvailable:/ { available = $2 } END {
            if (total > 0) printf "%d%%", (100 * (total - available) / total)
        }' /proc/meminfo)
        printf ' MEM %s' "${memory:---}"
        ;;
    uptime)
        seconds=$(awk '{ print int($1) }' /proc/uptime)
        days=$((seconds / 86400))
        hours=$(((seconds % 86400) / 3600))
        minutes=$(((seconds % 3600) / 60))
        if [[ "$days" -gt 0 ]]; then
            printf '󰔚 UP %dd %02dh' "$days" "$hours"
        else
            printf '󰔚 UP %02dh %02dm' "$hours" "$minutes"
        fi
        ;;
    network)
        network_traffic
        ;;
esac

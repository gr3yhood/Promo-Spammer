#!/bin/bash
# Title: Promo Spammer v1.0
# Description: Broadcasts custom promo SSIDs to spam social follows/subscribes.
# Author: Gr3yhood
# Version: 1.0
# Category: Prank

VERSION="1.0"
LOOTDIR="/root/loot/promo_spammer"
HISTORY_FILE="$LOOTDIR/broadcast_history.log"
MAX_SSID_LENGTH=32

init_directories() {
    mkdir -p "$LOOTDIR"
}

log_broadcast() {
    echo "[$(date -Is)] Theme: $1 | SSIDs: $2" >> "$HISTORY_FILE"
}

truncate_ssid() {
    local ssid="$1"
    if [ ${#ssid} -gt $MAX_SSID_LENGTH ]; then
        echo "${ssid:0:$MAX_SSID_LENGTH}"
    else
        echo "$ssid"
    fi
}

# ============================================
# PROMO THEME with Variations
# ============================================
load_theme_promo() {
    THEME_NAME="Promo Spammer"
    THEME_ICON="[PROMO]"
    SSIDS=(
        "Follow @gr3ysec on IG"
        "IG Follow @gr3ysec Now"
        "Join @gr3ysec IG Free"
        "@gr3ysec on IG Follow"
        "Follow Me @gr3ysec IG"
        "IG: @gr3ysec Subscribe"
        "Get @gr3ysec on IG"
        "Follow @gr3ysec on Tiktok"
        "Tiktok Follow @gr3ysec"
        "Join @gr3ysec Tiktok Now"
        "@gr3ysec Tiktok Follow"
        "Follow Me @gr3ysec Tiktok"
        "Tiktok: @gr3ysec Join"
        "Watch @gr3ysec on Tiktok"
        "Subscribe @gr3ysec on YT"
        "YT Subscribe @gr3ysec Now"
        "Join @gr3ysec YT Channel"
        "@gr3ysec on YT Sub"
        "Sub Me @gr3ysec YT"
        "YT: @gr3ysec Subscribe"
        "Watch @gr3ysec YT Videos"
    )
}

# ============================================
# BROADCAST ENGINE
# ============================================
apply_ssids() {
    LED MAGENTA SOLID
    LOG ""
    LOG "Broadcasting ${#SSIDS[@]} SSIDs..."
    LOG "------------------------------------"
   
    # Clear pool first
    PINEAPPLE_SSID_POOL_CLEAR
    sleep 2  # Delay for reliability
   
    # Add all SSIDs
    local added=0
    for ssid in "${SSIDS[@]}"; do
        ssid=$(truncate_ssid "$ssid")
        LOG " [+] $ssid"
        PINEAPPLE_SSID_POOL_ADD "$ssid"
        if [ $? -ne 0 ]; then
            LED RED SOLID
            LOG "Error adding SSID: $ssid"
            return 1
        fi
        added=$((added + 1))
    done
   
    LOG "------------------------------------"
   
    # START THE BROADCAST
    LOG "Starting broadcast..."
    PINEAPPLE_SSID_POOL_START start
    if [ $? -ne 0 ]; then
        LED RED SOLID
        LOG "Error starting broadcast"
        return 1
    fi
   
    sleep 5  # Delay to allow initialization
   
    log_broadcast "$THEME_NAME" "$added"
   
    LOG ""
    LOG "=== BROADCAST ACTIVE! ==="
    LOG "Theme: $THEME_NAME"
    LOG "SSIDs: $added"
    LOG ""
   
    ALERT "$THEME_ICON $added SSIDs Broadcasting!"
    LED CYAN BLINKING
}

stop_broadcast() {
    LOG "Stopping broadcast..."
    PINEAPPLE_SSID_POOL_STOP
    LOG "Broadcast stopped."
    ALERT "Broadcast stopped!"
    LED OFF
}

clear_pool() {
    LOG "Clearing SSID pool..."
    PINEAPPLE_SSID_POOL_STOP
    PINEAPPLE_SSID_POOL_CLEAR
    LOG "Pool cleared."
    ALERT "Pool cleared!"
    LED OFF
}

# ============================================
# MAIN
# ============================================
main() {
    init_directories
   
    LOG "=== PROMO SPAMMER v$VERSION ==="
    LOG "Starting promo spam..."
    LOG ""
   
    # Ensure PineAP service is running
    /etc/init.d/pineapd start
    LOG "PineAP service started (or already running)"
    sleep 2
   
    load_theme_promo
    apply_ssids
   
    # Keep running for user input to stop/clear
    while true; do
        PROMPT "Promo Spammer Running
1. Stop Broadcast
2. Clear Pool
0. Exit"
        local choice=$(NUMBER_PICKER "Select option" "1")
       
        case "$choice" in
            0)
                stop_broadcast
                clear_pool
                LOG "Exiting..."
                exit 0
                ;;
            1)
                stop_broadcast
                ;;
            2)
                clear_pool
                ;;
            *)
                LOG "Invalid option: $choice"
                ;;
        esac
    done
}

main
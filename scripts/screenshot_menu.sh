#!/bin/bash

# -----------------------------------------------------
# Configuration
# -----------------------------------------------------
DIR="$HOME/Pictures/Screenshots"
NAME="screenshot_$(date +%Y%m%d_%H%M%S).png"

# Ensure directory exists
if [ ! -d "$DIR" ]; then
    mkdir -p "$DIR"
fi

# -----------------------------------------------------
# Rofi Menu Functions
# -----------------------------------------------------

# Step 1: Select Mode
get_mode() {
    echo -e "🖥️  Fullscreen\n📐  Region\n🪟  Window" | \
    rofi -dmenu -p "1. Mode" -lines 3
}

# Step 2: Select Action
get_action() {
    echo -e "💾  Save to File\n📋  Copy to Clipboard\n🚀  Save & Copy" | \
    rofi -dmenu -p "2. Action" -lines 3
}

# Step 3: Select Delay
get_delay() {
    echo -e "⚡  Instant\n🕒  3 Seconds\n🕔  5 Seconds\n🕙  10 Seconds" | \
    rofi -dmenu -p "3. Delay" -lines 4
}

# -----------------------------------------------------
# Execution Logic
# -----------------------------------------------------

# 1. Get Selections
mode=$(get_mode)
[ -z "$mode" ] && exit 0 # Exit if cancelled

action=$(get_action)
[ -z "$action" ] && exit 0

delay_selection=$(get_delay)
[ -z "$delay_selection" ] && exit 0

# 2. Handle Delay
case $delay_selection in
    "⚡  Instant")    sleep_time=0 ;;
    "🕒  3 Seconds")  sleep_time=3 ;;
    "🕔  5 Seconds")  sleep_time=5 ;;
    "🕙  10 Seconds") sleep_time=10 ;;
    *)                sleep_time=0 ;;
esac

sleep $sleep_time

# 3. Determine Geometry (for Region/Window)
geom=""
if [[ "$mode" == *"Region"* ]]; then
    # For region, we run slurp AFTER the delay
    geom="-g $(slurp)"
    [ -z "$geom" ] && exit 0 # Exit if selection cancelled
elif [[ "$mode" == *"Window"* ]]; then
    # Get active window geometry
    geom="-g $(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')"
fi

# 4. Take Screenshot based on Action
notify-send "Screenshot" "Capturing in $sleep_time seconds..." -t 2000

case $action in
    "💾  Save to File")
        grim $geom "$DIR/$NAME"
        notify-send "Screenshot" "Saved to $DIR/$NAME"
        ;;
    "📋  Copy to Clipboard")
        grim $geom - | wl-copy
        notify-send "Screenshot" "Copied to Clipboard"
        ;;
    "🚀  Save & Copy")
        grim $geom "$DIR/$NAME"
        wl-copy < "$DIR/$NAME"
        notify-send "Screenshot" "Saved & Copied"
        ;;
esac

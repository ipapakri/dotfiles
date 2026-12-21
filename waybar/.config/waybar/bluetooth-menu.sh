#!/usr/bin/env bash
# Rofi Bluetooth menu for waybar
# Save as ~/.config/waybar/scripts/bluetooth-menu.sh and chmod +x it.
#  - lists paired devices; pick one to connect / disconnect
#  - power on / off
#  - "Pair new device" opens blueman-manager for scanning and pairing

ICON_ON=$'\U000f00af'     # 󰂯
ICON_CONN=$'\U000f00b1'   # 󰂱
ICON_OFF=$'\U000f00b2'    # 󰂲
ICON_ADD=$'\U000f0415'    # 󰐕

# Uses wofi; falls back to rofi if wofi isn't installed
menu() {
    if command -v wofi >/dev/null; then
        wofi --dmenu --insensitive --prompt "$1" --lines 8 --width 400
    else
        rofi -dmenu -i -p "$1"
    fi
}
notify() { command -v notify-send >/dev/null && notify-send -a Bluetooth "$1" "$2"; }

if ! bluetoothctl show | grep -q "Powered: yes"; then
    choice=$(printf '%s\n' "$ICON_ON  Power on" | menu "Bluetooth")
    [[ $choice == *"Power on" ]] && bluetoothctl power on >/dev/null && notify "Bluetooth" "Powered on"
    exit 0
fi

declare -A macs
lines=()

while read -r _ mac name; do
    [[ -z $mac ]] && continue
    if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
        label="$ICON_CONN  $name  (connected)"
    else
        label="$ICON_ON  $name"
    fi
    macs["$label"]=$mac
    lines+=("$label")
done < <(bluetoothctl devices Paired)

lines+=("$ICON_ADD  Pair new device" "$ICON_OFF  Power off")

choice=$(printf '%s\n' "${lines[@]}" | menu "Bluetooth")
[[ -z $choice ]] && exit 0

case "$choice" in
    *"Power off")
        bluetoothctl power off >/dev/null && notify "Bluetooth" "Powered off" ;;
    *"Pair new device")
        blueman-manager & ;;
    *)
        mac=${macs[$choice]}
        name=${choice#*  }; name=${name%  (connected)}
        if [[ $choice == *"(connected)" ]]; then
            bluetoothctl disconnect "$mac" >/dev/null && notify "Disconnected" "$name"
        else
            notify "Connecting…" "$name"
            if bluetoothctl connect "$mac" | grep -q "successful"; then
                notify "Connected" "$name"
            else
                notify "Failed to connect" "$name"
            fi
        fi ;;
esac

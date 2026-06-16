#!/bin/bash
# WiFi menu using wofi + nmcli

wifi_list() {
    nmcli -t -f SSID,SIGNAL,SECURITY device wifi list | awk -F: '
    NR>1 {
        ssid=$1; signal=$2; sec=$3
        if (ssid == "") ssid="<Hidden>"
        if (sec == "") sec="Open"
        else sec="Secured"
        printf "%-25s %3s%% %s\n", ssid, signal, sec
    }'
}

selected=$(wifi_list | wofi --dmenu --prompt "WiFi" --style ~/.config/wofi/style.css)
[ -z "$selected" ] && exit 0

ssid=$(echo "$selected" | awk '{print $1}')
if [ "$ssid" = "<Hidden>" ]; then
    notify-send "Cannot connect to hidden network from menu"
    exit 1
fi

if nmcli -t -f ACTIVE,SSID connection show --active | grep -q "^yes:$ssid\$"; then
    nmcli connection down "$ssid"
    notify-send "WiFi" "Disconnected from $ssid"
else
    if nmcli -t -f SSID connection show | grep -q "^$ssid\$"; then
        nmcli connection up "$ssid"
        notify-send "WiFi" "Connected to $ssid"
    else
        pass=$(wofi --dmenu --password --prompt "Password for $ssid" --style ~/.config/wofi/style.css)
        [ -n "$pass" ] || exit 0
        nmcli device wifi connect "$ssid" password "$pass"
        notify-send "WiFi" "Connected to $ssid"
    fi
fi

#!/bin/bash
# Swaybar Status Script - Catppuccin Mocha Clean Minimal Flat Theme

trap : USR1

# Catppuccin Mocha Color Palette
c_text="#cdd6f4"
c_dim="#585b70"
c_sep="#45475a"
c_red="#f38ba8"
c_peach="#fab387"
c_yellow="#f9e2af"
c_green="#a6e3a1"
c_blue="#89b4fa"
c_mauve="#cba6f7"
c_lavender="#b4befe"
c_cyan="#89dceb"

sep="<span foreground=\"${c_sep}\">  ·  </span>"

item() {
    local icon_color="$1"
    local icon="$2"
    local text="$3"
    if [ -n "$text" ]; then
        printf '<span foreground="%s">%s</span> <span foreground="%s">%s</span>' \
            "$icon_color" "$icon" "$c_text" "$text"
    else
        printf '<span foreground="%s">%s</span>' "$icon_color" "$icon"
    fi
}

# Detect static hardware paths once
bl_dir=""
for d in /sys/class/backlight/*; do
    [ -e "$d/brightness" ] && { bl_dir="$d"; break; }
done

bat_path=""
for d in /sys/class/power_supply/BAT*; do
    [ -e "$d/capacity" ] && { bat_path="$d"; break; }
done

while true; do
    parts=()

    # 1. Screen recording indicator (wf-recorder)
    if pgrep -x "wf-recorder" > /dev/null 2>&1; then
        parts+=("<span foreground=\"${c_red}\"><b>󰑋 REC</b></span>")
    fi

    # 2. Network (compact icon)
    net_up=""
    for iface in /sys/class/net/eth* /sys/class/net/en* /sys/class/net/usb*; do
        if [ -f "$iface/operstate" ] && [ "$(< "$iface/operstate")" = "up" ]; then
            net_up="eth"
            break
        fi
    done
    if [ "$net_up" = "eth" ]; then
        parts+=("$(item "$c_green" "󰈀" "")")
    else
        wifi_up=""
        for iface in /sys/class/net/wl*; do
            if [ -f "$iface/operstate" ] && [ "$(< "$iface/operstate")" = "up" ]; then
                wifi_up="1"
                break
            fi
        done
        if [ -n "$wifi_up" ]; then
            parts+=("$(item "$c_blue" "󰖩" "")")
        else
            parts+=("$(item "$c_dim" "󰤮" "")")
        fi
    fi

    # 3. Volume (wpctl)
    wp_out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)
    if [ -n "$wp_out" ]; then
        read -r _ vol muted <<< "$wp_out"
        vol_val=$(awk -v v="$vol" 'BEGIN { printf "%d", v * 100 }')
        if [ -n "$muted" ] || [ "$vol_val" -eq 0 ]; then
            parts+=("<span foreground=\"${c_dim}\">󰝟 Mute</span>")
        elif [ "$vol_val" -le 30 ]; then
            parts+=("$(item "$c_peach" "󰕿" "${vol_val}%")")
        elif [ "$vol_val" -le 70 ]; then
            parts+=("$(item "$c_peach" "󰖀" "${vol_val}%")")
        else
            parts+=("$(item "$c_peach" "󰕾" "${vol_val}%")")
        fi
    fi

    # 4. Brightness (sysfs)
    if [ -n "$bl_dir" ]; then
        read -r cur_b < "$bl_dir/brightness"
        read -r max_b < "$bl_dir/max_brightness"
        if [ "$max_b" -gt 0 ]; then
            bri_val=$(( cur_b * 100 / max_b ))
            if [ "$bri_val" -le 33 ]; then
                bri_icon="󰃞"
            elif [ "$bri_val" -le 66 ]; then
                bri_icon="󰃟"
            else
                bri_icon="󰃠"
            fi
            parts+=("$(item "$c_yellow" "$bri_icon" "${bri_val}%")")
        fi
    fi

    # 5. RAM Usage
    ram_val=$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {if (t>0) printf "%d", (t-a)*100/t}' /proc/meminfo 2>/dev/null || true)
    if [ -n "$ram_val" ]; then
        if [ "$ram_val" -ge 85 ]; then
            ram_color="$c_red"
        elif [ "$ram_val" -ge 65 ]; then
            ram_color="$c_peach"
        else
            ram_color="$c_mauve"
        fi
        parts+=("$(item "$ram_color" "󰘚" "${ram_val}%")")
    fi

    # 6. Battery
    if [ -n "$bat_path" ]; then
        read -r cap < "$bat_path/capacity"
        read -r status < "$bat_path/status"

        if [ "$status" = "Charging" ]; then
            bat_icon="󰂄"
            bat_color="$c_green"
        elif [ "$status" = "Full" ]; then
            bat_icon="󰁹"
            bat_color="$c_green"
        elif [ "$cap" -le 10 ]; then
            bat_icon="󰂃"
            bat_color="$c_red"
        elif [ "$cap" -le 20 ]; then
            bat_icon="󰁺"
            bat_color="$c_peach"
        elif [ "$cap" -le 40 ]; then
            bat_icon="󰁼"
            bat_color="$c_yellow"
        elif [ "$cap" -le 60 ]; then
            bat_icon="󰁾"
            bat_color="$c_green"
        elif [ "$cap" -le 80 ]; then
            bat_icon="󰂀"
            bat_color="$c_green"
        else
            bat_icon="󰁹"
            bat_color="$c_green"
        fi
        parts+=("$(item "$bat_color" "$bat_icon" "${cap}%")")
    fi

    # 7. Date & Time
    date_part=$(date +'%d/%m')
    time_part=$(date +'%H:%M')
    parts+=("<span foreground=\"${c_lavender}\">󰃭</span> <span foreground=\"${c_text}\">${date_part}</span>  <span foreground=\"${c_cyan}\">󱑆</span> <span foreground=\"${c_text}\"><b>${time_part}</b></span>")

    # 8. Arch Logo
    parts+=("<span foreground=\"${c_cyan}\">󰣇</span>")

    # Join parts with separator
    out=""
    for i in "${!parts[@]}"; do
        if [ "$i" -gt 0 ]; then
            out+="${sep}"
        fi
        out+="${parts[$i]}"
    done

    echo "${out} "
    sleep 2 &
    wait $!
done

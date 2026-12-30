# The hardware controls also work with Waybar stopped. Only the HUD listens
# for these session-bus signals; no player metadata crosses the shell.
export LC_ALL=C
case "$1" in
    focus) exec makoctl mode -t do-not-disturb ;;
    play-pause|previous|next)
        # Match the island: playing before paused, then by instance name.
        fallback='' paused=''
        while read -r player status; do
            if [[ $status == Playing ]]; then exec playerctl -p "$player" "$1"; fi
            if [[ $status == Paused && ! $paused ]]; then paused=$player; fi
            if [[ ! $fallback ]]; then fallback=$player; fi
        done < <(playerctl -a status --format '{{playerInstance}} {{status}}' | sort)
        [[ $fallback ]] || exit 0
        exec playerctl -p "${paused:-$fallback}" "$1"
        ;;
esac

# Serialize read-modify-write during key repeat.
exec 9>"$XDG_RUNTIME_DIR/panel-control.lock"
flock 9
muted=false
case "$1" in
    volume-up|volume-down|mute)
        sink=@DEFAULT_AUDIO_SINK@
        case "$1" in
            volume-up) wpctl set-volume -l 1 "$sink" 5%+ ;;
            volume-down) wpctl set-volume "$sink" 5%- ;;
            mute) wpctl set-mute "$sink" toggle ;;
        esac
        state=$(wpctl get-volume "$sink")
        [[ $state =~ ^Volume:\ ([0-9]+)\.([0-9]{2}) ]] || exit 1
        level=$((100 * BASH_REMATCH[1] + 10#${BASH_REMATCH[2]}))
        if [[ $state == *MUTED* ]]; then muted=true; fi
        kind=volume
        ;;
    brightness-up|brightness-down)
        # Use the same logind session and linear scale as Waybar's slider.
        panel=apple-panel-bl
        max=$(<"/sys/class/backlight/$panel/max_brightness")
        current=$(<"/sys/class/backlight/$panel/brightness")
        step=$(((max + 10) / 20))
        if [[ $1 == brightness-down ]]; then step=$((-step)); fi
        target=$((current + step))
        floor=$(((max + 99) / 100))
        if ((target < floor)); then target=$floor; fi
        if ((target > max)); then target=$max; fi
        busctl --system call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
            org.freedesktop.login1.Session SetBrightness ssu backlight "$panel" "$target"
        level=$(((target * 100 + max / 2) / max))
        kind=brightness
        ;;
    *) exit 2 ;;
esac
busctl --user emit /org/waybar/Island org.waybar.Island Level sub "$kind" "$level" "$muted"

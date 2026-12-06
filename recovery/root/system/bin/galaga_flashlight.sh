#!/system/bin/sh
# OrangeFox flashlight shim for MTK flashlight_core.
# OrangeFox reads and writes <OF_FL_PATH1>/brightness (0 means off, max means on).
# This kernel exposes flashlight_torch instead of a plain brightness node.
# Each torch write is a TYPE CT PART TORCH_STATUS tuple per flash channel.
# /tmp/flashlight is the software front end and this poller maps brightness to MTK tuples.

NODE=/sys/class/flashlight_core/flashlight/flashlight_torch
DIR=/tmp/flashlight

while [ ! -e "$NODE" ]; do
    sleep 1
done

mkdir -p "$DIR"
echo 1 > "$DIR/max_brightness"
echo 0 > "$DIR/brightness"

last=0
while true; do
    value=$(cat "$DIR/brightness" 2>/dev/null)
    if [ "$value" != "$last" ]; then
        case "$value" in
            0|"")
                # Turn torch off for both channels.
                echo "0 0 0 0" > "$NODE"
                echo "0 1 0 0" > "$NODE"
                ;;
            *)
                # Turn torch on for both channels.
                echo "0 0 0 1" > "$NODE"
                echo "0 1 0 1" > "$NODE"
                ;;
        esac
        last="$value"
    fi
    sleep 1
done

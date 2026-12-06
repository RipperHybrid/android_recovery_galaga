#!/system/bin/sh
# OrangeFox flashlight shim for MTK flashlight_core.
#
# OrangeFox drives a torch by reading/writing <OF_FL_PATH1>/brightness
# (0 = off, max_brightness = on). This kernel exposes a single
# flashlight_torch node instead, and each write is a full
# "TYPE CT PART TORCH_STATUS" tuple per flash channel.
#
# So /tmp/flashlight is a software front-end (OF_FL_PATH1 points here) and
# this poller translates brightness changes into the MTK tuples. It waits for
# the node because TWRP loads the flashlight modules after init starts.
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
                echo "0 0 0 0" > "$NODE"
                echo "0 1 0 0" > "$NODE"
                ;;
            *)
                echo "0 0 0 1" > "$NODE"
                echo "0 1 0 1" > "$NODE"
                ;;
        esac
        last="$value"
    fi
    sleep 1
done

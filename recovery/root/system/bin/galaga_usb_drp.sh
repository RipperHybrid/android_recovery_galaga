#!/system/bin/sh
# Keep the Type-C port in dual role mode so OTG devices receive VBUS.
# The tcpc driver resets the role to sink when a device detaches.
# Rewrite the role only when it has drifted away from DRP.

ROLE=/sys/class/tcpc/type_c_port0/typec_role

while [ ! -e "$ROLE" ]; do
    sleep 1
done

last=""
while true; do
    state=$(cat "$ROLE" 2>/dev/null)
    if [ "$state" != "DRP" ]; then
        echo 3 > "$ROLE"
    fi
    if [ "$state" != "$last" ]; then
        echo "galaga_usb_drp: role $state" > /dev/kmsg
        last="$state"
    fi
    sleep 1
done

#!/bin/bash
ACTIVE=$(sudo -n wg show interfaces 2>/dev/null)

if [[ -z "$ACTIVE" ]]; then
    echo '{"text":"","tooltip":"VPN Disconnected","class":"disconnected"}'
else
    echo "{\"text\":\"󰖂\",\"tooltip\":\"VPN: ${ACTIVE}\",\"class\":\"connected\"}"
fi

#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

ROUTER_DIR=$(dirname "$(realpath "$0")")
SECRETS_FILE=$(realpath --canonicalize-missing "$ROUTER_DIR/../secrets/router.env")
UCI_DEFAULTS=$ROUTER_DIR/common/files/etc/uci-defaults/90-club-network
KNOWN_HOSTS=$ROUTER_DIR/.known_hosts
KEY_CHECK_PORT=2222
KEY_CHECK_PIDFILE=/var/run/dropbear-key-check.pid

die() {
	echo "error: $*" >&2
	exit 1
}

require() {
	local name=$1
	local value=$2
	if [[ -z $value ]]; then
		die "$name is not set in $SECRETS_FILE"
	fi
}

router_address() {
	grep --max-count=1 "^set network\.lan\.ipaddr=" "$UCI_DEFAULTS" | cut --delimiter="'" --fields=2
}

on_router() {
	ssh "${ssh_options[@]}" "root@$router" "$@"
}

key_login_works() {
	on_router dropbear -s -g -p "$KEY_CHECK_PORT" -P "$KEY_CHECK_PIDFILE"

	local result=0
	ssh "${ssh_options[@]}" \
		-o BatchMode=yes \
		-o ConnectionAttempts=3 \
		-o HostKeyAlias="$router" \
		-p "$KEY_CHECK_PORT" \
		"root@$router" true || result=$?

	local pid
	pid=$(on_router cat "$KEY_CHECK_PIDFILE")
	on_router kill "$pid"
	return "$result"
}

if [[ ! -f $SECRETS_FILE ]]; then
	die "$SECRETS_FILE is missing, copy secrets.example/router.env and fill it in"
fi
source "$SECRETS_FILE"

require SSH_KEY "${SSH_KEY:-}"
require WIFI_SSID "${WIFI_SSID:-}"
require WIFI_KEY "${WIFI_KEY:-}"
enable_wan=${ENABLE_WAN:-0}

public_key=$SSH_KEY.pub
if [[ ! -f $SSH_KEY ]]; then
	die "private key $SSH_KEY does not exist"
fi
if ! ssh-keygen -l -f "$public_key" > /dev/null; then
	die "$public_key is not a valid public key"
fi

if [[ $WIFI_SSID == *"'"* || $WIFI_KEY == *"'"* ]]; then
	die "WIFI_SSID and WIFI_KEY must not contain single quotes"
fi
if (( ${#WIFI_KEY} < 8 || ${#WIFI_KEY} > 63 )); then
	die "WIFI_KEY must be between 8 and 63 characters (WPA2)"
fi
if [[ $enable_wan != 0 && $enable_wan != 1 ]]; then
	die "ENABLE_WAN must be 0 or 1"
fi

router=$(router_address) || die "network.lan.ipaddr is missing from $UCI_DEFAULTS"

ssh_options=(
	-o UserKnownHostsFile="$KNOWN_HOSTS"
	-o StrictHostKeyChecking=accept-new
	-o IdentitiesOnly=yes
	-i "$SSH_KEY"
)

echo "installing $public_key on $router"
on_router "cat > /etc/dropbear/authorized_keys && chmod 600 /etc/dropbear/authorized_keys" < "$public_key"

echo "checking key login on a temporary dropbear without password logins"
if ! key_login_works; then
	die "key login failed, password login stays enabled"
fi

echo "applying configuration"
on_router uci batch <<EOF
set dropbear.@dropbear[0].PasswordAuth='off'
set dropbear.@dropbear[0].RootPasswordAuth='off'
set wireless.radio0.country='BG'
set wireless.radio0.disabled='0'
set wireless.default_radio0.ssid='$WIFI_SSID'
set wireless.default_radio0.encryption='psk2'
set wireless.default_radio0.key='$WIFI_KEY'
set network.wan.auto='$enable_wan'
commit
EOF

if ! on_router reload_config; then
	echo "warning: the connection closed during reload_config, expected if dropbear restarted" >&2
fi
echo "done: $router"

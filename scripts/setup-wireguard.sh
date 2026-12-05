#!/usr/bin/env bash
# setup-wireguard.sh — Generate WireGuard server + Desktop / iPad / iPhone configs & QR codes
# Usage: sudo bash scripts/setup-wireguard.sh <endpoint:port> [lan_subnet]
# Example: sudo bash scripts/setup-wireguard.sh vpn.example.com:51820 192.168.1.0/24
set -euo pipefail

ENDPOINT="${1:?Usage: sudo bash scripts/setup-wireguard.sh <endpoint:port> [lan_subnet]}"
LAN_SUBNET="${2:-192.168.1.0/24}"
WG_DIR="/etc/wireguard"
CLIENTS_DIR="${PWD}/clients"
PORT="${ENDPOINT##*:}"
LAN_IF="$(ip route show default | awk '/default/ {print $5; exit}')"

if ! command -v wg >/dev/null 2>&1 || ! command -v qrencode >/dev/null 2>&1; then
    echo "Please install wireguard-tools and qrencode first (e.g. pacman -S wireguard-tools qrencode / apt install wireguard qrencode)." >&2
    exit 1
fi

umask 077
mkdir -p "$WG_DIR" "$CLIENTS_DIR"

if [ ! -f "$WG_DIR/server.key" ]; then
    wg genkey | tee "$WG_DIR/server.key" | wg pubkey > "$WG_DIR/server.pub"
fi
SERVER_PRIV="$(cat "$WG_DIR/server.key")"
SERVER_PUB="$(cat "$WG_DIR/server.pub")"

cat > "$WG_DIR/wg0.conf" <<EOF
[Interface]
Address = 10.66.66.1/24
ListenPort = ${PORT}
PrivateKey = ${SERVER_PRIV}
PostUp = sysctl -w net.ipv4.ip_forward=1; iptables -A FORWARD -i %i -j ACCEPT; iptables -t nat -A POSTROUTING -o ${LAN_IF} -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -t nat -D POSTROUTING -o ${LAN_IF} -j MASQUERADE
EOF

gen_client() {
    local name="$1" ip="$2"
    if [ ! -f "$CLIENTS_DIR/${name}.key" ]; then
        wg genkey | tee "$CLIENTS_DIR/${name}.key" | wg pubkey > "$CLIENTS_DIR/${name}.pub"
    fi
    local cpriv cpub
    cpriv="$(cat "$CLIENTS_DIR/${name}.key")"
    cpub="$(cat "$CLIENTS_DIR/${name}.pub")"

    cat >> "$WG_DIR/wg0.conf" <<EOF

# ${name}
[Peer]
PublicKey = ${cpub}
AllowedIPs = ${ip}/32
EOF

    cat > "$CLIENTS_DIR/${name}.conf" <<EOF
[Interface]
PrivateKey = ${cpriv}
Address = ${ip}/32
DNS = 223.5.5.5, 1.1.1.1
MTU = 1380

[Peer]
PublicKey = ${SERVER_PUB}
Endpoint = ${ENDPOINT}
AllowedIPs = 10.66.66.0/24, ${LAN_SUBNET}
PersistentKeepalive = 25
EOF
}

gen_client "desktop" "10.66.66.2"
gen_client "ipad"    "10.66.66.3"
gen_client "iphone"  "10.66.66.4"

cat > "$CLIENTS_DIR/.gitignore" <<'EOF'
*
!.gitignore
EOF

qrencode -o "$CLIENTS_DIR/ipad-qr.png" -s 8 < "$CLIENTS_DIR/ipad.conf"
qrencode -o "$CLIENTS_DIR/iphone-qr.png" -s 8 < "$CLIENTS_DIR/iphone.conf"

systemctl enable --now wg-quick@wg0
echo "✅ WireGuard server enabled on UDP ${PORT}. Forward WAN UDP ${PORT} to this host."
echo "   Client configs & QR PNGs written to ${CLIENTS_DIR} (chmod 600, gitignored)."

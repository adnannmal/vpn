#!/usr/bin/env bash
set -e

WG_INTERFACE="wg0"
WG_PORT="51820"
SERVER_VPN_IP="10.0.0.1/24"
CLIENT_VPN_IP="10.0.0.2/32"
DNS_SERVER="1.1.1.1"

echo "[1] Installing WireGuard..."
sudo apt update
sudo apt install -y wireguard

echo "[2] Enable IP forwarding..."
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-wireguard.conf
sudo sysctl --system

echo "[3] Generate keys..."
wg genkey | tee server_private.key | wg pubkey > server_public.key
wg genkey | tee client_private.key | wg pubkey > client_public.key

SERVER_PRIVATE=$(cat server_private.key)
SERVER_PUBLIC=$(cat server_public.key)
CLIENT_PRIVATE=$(cat client_private.key)
CLIENT_PUBLIC=$(cat client_public.key)

echo "[4] Detect network interface..."
IFACE=$(ip route get 1.1.1.1 | awk '{print $5; exit}')

echo "[5] Create server config..."
sudo mkdir -p /etc/wireguard

sudo tee /etc/wireguard/${WG_INTERFACE}.conf > /dev/null <<EOF
[Interface]
Address = ${SERVER_VPN_IP}
ListenPort = ${WG_PORT}
PrivateKey = ${SERVER_PRIVATE}
PostUp = iptables -t nat -A POSTROUTING -o ${IFACE} -j MASQUERADE
PostDown = iptables -t nat -D POSTROUTING -o ${IFACE} -j MASQUERADE

[Peer]
PublicKey = ${CLIENT_PUBLIC}
AllowedIPs = ${CLIENT_VPN_IP}
EOF

echo "[6] Create client config..."
cat > client.conf <<EOF
[Interface]
PrivateKey = ${CLIENT_PRIVATE}
Address = ${CLIENT_VPN_IP}
DNS = ${DNS_SERVER}

[Peer]
PublicKey = ${SERVER_PUBLIC}
Endpoint = YOUR_SERVER_IP:${WG_PORT}
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

echo "[7] Start VPN..."
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0

echo "DONE ✅"
echo "Client config saved as client.conf"
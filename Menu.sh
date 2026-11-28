#!/bin/bash
set -e

mkdir -p /etc/xray /etc/slowdns /etc/tunnel /usr/local/bin /usr/local/etc/xray
touch /etc/tunnel/vless.db /etc/tunnel/trojan.db
echo "art99.my.id" > /etc/xray/domain
echo "ns.art99.my.id" > /etc/slowdns/ns

apt update -y
apt install -y curl wget socat net-tools unzip jq dropbear iptables-persistent

# 1. Dropbear SSH (Port 143)
sed -i 's/NO_START=1/NO_START=0/g' /etc/default/dropbear
sed -i 's/DROPBEAR_PORT=22/DROPBEAR_PORT=143/g' /etc/default/dropbear
systemctl enable --now dropbear

# 2. Xray-core (VLESS Port 80 & Trojan Port 8080)
[ ! -f /usr/local/bin/xray ] && bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
INIT_UUID=$(cat /proc/sys/kernel/random/uuid)

cat <<JSON > /usr/local/etc/xray/config.json
{
  "inbounds": [
    {
      "port": 80,
      "protocol": "vless",
      "settings": {
        "clients": [
          { "id": "$INIT_UUID" }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "/vless" }
      }
    },
    {
      "port": 8080,
      "protocol": "trojan",
      "settings": {
        "clients": [
          { "password": "$INIT_UUID" }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "/trojan" }
      }
    }
  ],
  "outbounds": [
    { "protocol": "freedom" }
  ]
}
JSON
systemctl daemon-reload
systemctl enable --now xray
systemctl restart xray

# 3. DNSTT SlowDNS (ns.art99.my.id -> Port 5300)
pkill -f dnstt-server || true
[ ! -f /usr/local/bin/dnstt-server ] && wget -qO /usr/local/bin/dnstt-server https://dnstt.network/dnstt-server-linux-amd64
chmod +x /usr/local/bin/dnstt-server
if [ ! -f /etc/slowdns/server.key ]; then
  /usr/local/bin/dnstt-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub
fi

cat <<SVC > /etc/systemd/system/dnstt-server.service
[Unit]
Description=DNSTT SlowDNS Server
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/dnstt-server -udp :5300 -privkey-file /etc/slowdns/server.key ns.art99.my.id 127.0.0.1:22
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
SVC

systemctl daemon-reload
systemctl enable --now dnstt-server
systemctl restart dnstt-server

# 4. Buka Port & Redirect UDP 53 -> 5300
iptables -I INPUT -p tcp --dport 22 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 80 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 143 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 443 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 8080 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p udp --dport 53 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null || true
iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
netfilter-persistent save

# 5. Update Menu
wget -qO /usr/local/bin/menu https://raw.githubusercontent.com/alfenardiansyah/Vpn/main/Menu.sh
chmod +x /usr/local/bin/menu
    2|02)
      clear
      read -p "Nama / Username SlowDNS : " dns_user
      read -p "Sandi / Password SlowDNS  : " dns_pass
      read -p "Masa aktif (hari)         : " dns_exp
      useradd -e "$(date -d "+$dns_exp days" +"%Y-%m-%d")" -s /bin/false -M "$dns_user" 2>/dev/null || useradd -e "$(date -d "+$dns_exp days" +"%Y-%m-%d")" -s /bin/false "$dns_user"
      echo "$dns_user:$dns_pass" | chpasswd
      PUB_SLOW=$(cat /etc/slowdns/server.pub 2>/dev/null || echo "41fdd6a103a7e6e55158a718cff062b764e2d0e4c10469bc4f62d50e6f5ecb1c")
      UUID_DNS=$(jq -r '.inbounds[0].settings.clients[0].id // empty' /usr/local/etc/xray/config.json 2>/dev/null)
      [ -z "$UUID_DNS" ] && UUID_DNS=$(cat /proc/sys/kernel/random/uuid)
      echo "=== AKUN SLOWDNS (DNSTT) ==="
      echo "Domain      : $DOMAIN"
      echo "Nameserver  : $NS_DNS"
      echo "Public Key  : $PUB_SLOW"
      echo "UUID        : $UUID_DNS"
      echo "Port UDP    : 53 (Redirect ke 5300)"
      echo "Nama (User) : $dns_user"
      echo "Sandi (Pass): $dns_pass"
      echo "Expired     : $dns_exp hari"
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;

cat <<'EOF' > Setup.sh
#!/bin/bash
set -e
mkdir -p /etc/xray /etc/slowdns /etc/tunnel /usr/local/bin
touch /etc/tunnel/vless.db /etc/tunnel/trojan.db
echo "art99.my.id" > /etc/xray/domain
echo "ns.art99.my.id" > /etc/slowdns/ns

apt update -y
apt install -y curl wget socat net-tools unzip jq dropbear iptables-persistent

sed -i 's/NO_START=1/NO_START=0/g' /etc/default/dropbear
sed -i 's/DROPBEAR_PORT=22/DROPBEAR_PORT=143/g' /etc/default/dropbear
systemctl enable --now dropbear

bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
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
systemctl enable --now xray

wget -qO /usr/local/bin/dnstt-server https://dnstt.network/dnstt-server-linux-amd64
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

iptables -I INPUT -p tcp --dport 22 -j ACCEPT
iptables -I INPUT -p tcp --dport 80 -j ACCEPT
iptables -I INPUT -p tcp --dport 143 -j ACCEPT
iptables -I INPUT -p tcp --dport 443 -j ACCEPT
iptables -I INPUT -p tcp --dport 8080 -j ACCEPT
iptables -I INPUT -p udp --dport 53 -j ACCEPT
iptables -I INPUT -p udp --dport 5300 -j ACCEPT
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
netfilter-persistent save

wget -qO /usr/local/bin/menu https://raw.githubusercontent.com/alfenardiansyah/Vpn/main/Menu.sh
chmod +x /usr/local/bin/menu

echo "SEMUA SERVICE AKTIF! Ketik 'menu' untuk membuka panel."
EOF
chmod +x Setup.sh && ./Setup.sh && menu
mkdir -p /usr/local/etc/xray
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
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

/usr/local/bin/xray run -test -config /usr/local/etc/xray/config.json
systemctl daemon-reload && systemctl enable --now xray
pkill -f dnstt-server || true
mkdir -p /etc/slowdns /usr/local/bin
echo "ns.art99.my.id" > /etc/slowdns/ns
[ ! -f /usr/local/bin/dnstt-server ] && wget -qO /usr/local/bin/dnstt-server https://dnstt.network/dnstt-server-linux-amd64
chmod +x /usr/local/bin/dnstt-server
if [ ! -f /etc/slowdns/server.key ]; then
  /usr/local/bin/dnstt-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub
fi

cat <<'EOF' > /etc/systemd/system/dnstt-server.service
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
EOF

iptables -t nat -C PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
systemctl daemon-reload
systemctl enable --now dnstt-server
echo "STATUS DNSTT: $(systemctl is-active dnstt-server)"
echo "PUBLIC KEY  : $(cat /etc/slowdns/server.pub)"

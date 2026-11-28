#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN ARDIANSYAH - AUTOSCRIPT SETUP INSTALLER
# ═══════════════════════════════════════════════════════════

# Pastikan dijalankan sebagai root
if [[ $EUID -ne 0 ]]; then
   echo -e "\033[1;31mScript ini harus dijalankan sebagai root (sudo su)!\033[0m" 
   exit 1
fi

clear
echo -e "\033[1;36m══════════════════════════════════════════════════\033[0m"
echo -e "\033[1;32m       INSTALLING ALFEN ARDIANSYAH AUTOSCRIPT     \033[0m"
echo -e "\033[1;36m══════════════════════════════════════════════════\033[0m"
sleep 2

# ── 1. Update & Install Dependensi ──────────────────────────
echo -e "\n\033[1;33m[1/6] Mengupdate sistem & menginstal paket dasar...\033[0m"
export DEBIAN_FRONTEND=noninteractive
apt update -y
apt install -y curl wget socat net-tools unzip jq dropbear iptables-persistent netfilter-persistent

# Siapkan Direktori
mkdir -p /etc/xray /etc/slowdns /etc/tunnel /usr/local/bin /usr/local/etc/xray
touch /etc/tunnel/vless.db /etc/tunnel/trojan.db /var/log/tunnel-menu.log

# Set Domain Default (Bisa diubah nanti di menu no.20)
echo "art99.my.id" > /etc/xray/domain
echo "ns.art99.my.id" > /etc/slowdns/ns

# ── 2. Setup Dropbear SSH (Port 143) ────────────────────────
echo -e "\n\033[1;33m[2/6] Mengkonfigurasi Dropbear SSH (Port 143)...\033[0m"
sed -i 's/NO_START=1/NO_START=0/g' /etc/default/dropbear
sed -i 's/DROPBEAR_PORT=22/DROPBEAR_PORT=143/g' /etc/default/dropbear
systemctl enable dropbear
systemctl restart dropbear

# ── 3. Setup Xray (VLESS Port 80 & Trojan Port 8080) ────────
echo -e "\n\033[1;33m[3/6] Menginstal Xray-Core & Konfigurasi...\033[0m"
if [ ! -f /usr/local/bin/xray ]; then
  bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
fi

# Buat config Xray jika belum ada
if [ ! -f /usr/local/etc/xray/config.json ]; then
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
fi

systemctl daemon-reload
systemctl enable xray
systemctl restart xray

# ── 4. Setup DNSTT SlowDNS ──────────────────────────────────
echo -e "\n\033[1;33m[4/6] Menginstal SlowDNS (DNSTT)...\033[0m"
pkill -f dnstt-server || true
if [ ! -f /usr/local/bin/dnstt-server ]; then
  wget -qO /usr/local/bin/dnstt-server https://dnstt.network/dnstt-server-linux-amd64
fi
chmod +x /usr/local/bin/dnstt-server

# Generate Key jika belum ada
if [ ! -f /etc/slowdns/server.key ]; then
  /usr/local/bin/dnstt-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub
fi

# Buat Service Systemd untuk SlowDNS
NS_DOMAIN=$(cat /etc/slowdns/ns)
cat <<SVC > /etc/systemd/system/dnstt-server.service
[Unit]
Description=DNSTT SlowDNS Server
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/dnstt-server -udp :5300 -privkey-file /etc/slowdns/server.key $NS_DOMAIN 127.0.0.1:22
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
SVC

systemctl daemon-reload
systemctl enable dnstt-server
systemctl restart dnstt-server

# ── 5. Buka Port & Forwarding Iptables ──────────────────────
echo -e "\n\033[1;33m[5/6] Mengatur Firewall & Port Forwarding (UDP 53 -> 5300)...\033[0m"
# Buka Port TCP
iptables -I INPUT -p tcp --dport 22 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 80 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 143 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 443 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 8080 -j ACCEPT 2>/dev/null || true

# Buka Port UDP SlowDNS & Forwarding
iptables -I INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p udp --dport 53 -j ACCEPT 2>/dev/null || true
iptables -t nat -A PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || true

# Simpan Iptables
netfilter-persistent save 2>/dev/null || iptables-save > /etc/iptables/rules.v4

# ── 6. Instal Menu Script ───────────────────────────────────
echo -e "\n\033[1;33m[6/6] Memasang Menu Autoscript...\033[0m"
# Script menu diasumsikan ada di link Github kamu, atau bisa copy manual.
# Di sini kita set permission aja jika file menu sudah ada di /usr/local/bin/menu
if [ -f /usr/local/bin/menu ]; then
    chmod +x /usr/local/bin/menu
else
    echo -e "\033[1;31mPERHATIAN: File /usr/local/bin/menu belum ada.\033[0m"
    echo -e "Silakan unduh script menu dari GitHub kamu dengan perintah:"
    echo -e "\033[1;32mwget -O /usr/local/bin/menu https://raw.githubusercontent.com/USERNAME/REPO/main/menu.sh\033[0m"
    echo -e "lalu jalankan: \033[1;32mchmod +x /usr/local/bin/menu\033[0m"
fi

# ── Selesai ─────────────────────────────────────────────────
clear
echo -e "\033[1;32m══════════════════════════════════════════════════\033[0m"
echo -e "\033[1;32m         INSTALASI SELESAI & BERHASIL!            \033[0m"
echo -e "\033[1;32m══════════════════════════════════════════════════\033[0m"
echo -e "\033[1;37mLayanan yang aktif:\033[0m"
echo -e " - Dropbear SSH (Port 143)"
echo -e " - Xray VLESS (Port 80 WS)"
echo -e " - Xray Trojan (Port 8080 WS)"
echo -e " - SlowDNS/DNSTT (UDP 53 -> 5300)"
echo ""
echo -e "Ketik \033[1;33mmenu\033[0m untuk membuka panel autoscript."
echo -e "\033[1;32m══════════════════════════════════════════════════\033[0m"

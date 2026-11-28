cat > /root/setup.sh << 'SETUPEOF'
#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  SETUP AUTOINSTALLER - Sinkron dengan Menu v6.4
#  Target: Ubuntu 20.04/22.04 x86_64
# ═══════════════════════════════════════════════════════════

set -e
RED='\033[1;31m'; GRN='\033[1;32m'; CYN='\033[1;36m'; R='\033[0m'
info() { echo -e "${CYN}[INFO]${R} $*"; }
ok()   { echo -e "${GRN}[OK]${R} $*"; }

# ── 0. Cek root ──────────────────────────────────────────
[[ $EUID -ne 0 ]] && { echo "Jalankan sebagai root!"; exit 1; }

# ── 1. Input Domain ──────────────────────────────────────
read -p "Masukkan domain (contoh: vpn.domainkamu.com): " DOMAIN
[[ -z "$DOMAIN" ]] && { echo "Domain wajib diisi!"; exit 1; }
info "Domain: $DOMAIN"

# ── 2. Update & Install Dependensi ───────────────────────
info "Update package & install dependensi..."
apt update -y && apt upgrade -y
apt install -y curl wget jq unzip net-tools lsb-release python3 \
  dropbear nginx haproxy certbot uuid-runtime cron

# Pastikan folder penting ada
mkdir -p /etc/xray /etc/tunnel /etc/slowdns /var/log
touch /etc/xray/domain /etc/slowdns/ns /var/log/tunnel-menu.log
touch /etc/tunnel/vless.db /etc/tunnel/trojan.db /etc/tunnel/vmess.db
echo "$DOMAIN" > /etc/xray/domain
echo "ns.$DOMAIN" > /etc/slowdns/ns
ok "Dependensi & direktori siap."

# ── 3. Install Xray-core ─────────────────────────────────
info "Install Xray-core..."
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install -u root
ok "Xray terinstall."

# ── 4. Buat Config Xray (3 Inbound: VLESS, Trojan, VMess) ─
info "Membuat config Xray..."
UUID_VLESS=$(cat /proc/sys/kernel/random/uuid)
UUID_VMESS=$(cat /proc/sys/kernel/random/uuid)
PASS_TROJAN=$(cat /proc/sys/kernel/random/uuid | tr -d '-')

cat > /usr/local/etc/xray/config.json << XRAYEOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": 10001,
      "listen": "127.0.0.1",
      "protocol": "vless",
      "settings": {
        "clients": [],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "/vless" }
      },
      "tag": "vless-ws"
    },
    {
      "port": 10002,
      "listen": "127.0.0.1",
      "protocol": "trojan",
      "settings": {
        "clients": []
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "/trojan" }
      },
      "tag": "trojan-ws"
    },
    {
      "port": 10003,
      "listen": "127.0.0.1",
      "protocol": "vmess",
      "settings": {
        "clients": []
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "/vmess" }
      },
      "tag": "vmess-ws"
    }
  ],
  "outbounds": [
    { "protocol": "freedom", "tag": "direct" },
    { "protocol": "blackhole", "tag": "block" }
  ],
  "routing": {
    "rules": [
      { "type": "field", "ip": ["geoip:private"], "outboundTag": "block" }
    ]
  }
}
XRAYEOF

systemctl enable xray
systemctl restart xray
ok "Config Xray dibuat (inbound index 0=VLESS, 1=Trojan, 2=VMess)."

# ── 5. Konfigurasi Nginx (Reverse Proxy WS) ──────────────
info "Konfigurasi Nginx..."
cat > /etc/nginx/sites-available/tunnel << NGINXEOF
server {
    listen 80;
    server_name $DOMAIN;

    location /vless {
        proxy_pass http://127.0.0.1:10001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
    }
    location /trojan {
        proxy_pass http://127.0.0.1:10002;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
    }
    location /vmess {
        proxy_pass http://127.0.0.1:10003;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
    }
    location / {
        return 404;
    }
}
NGINXEOF
ln -sf /etc/nginx/sites-available/tunnel /etc/nginx/sites-enabled/tunnel
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx
ok "Nginx reverse proxy siap."

# ── 6. Konfigurasi Dropbear (SSH) ────────────────────────
info "Konfigurasi Dropbear..."
cat > /etc/default/dropbear << DROPBEAREOF
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 109 -p 143 -p 22"
DROPBEAR_BANNER="/etc/issue.net"
DROPBEAR_RECEIVE_WINDOW=65536
DROPBEAREOF
systemctl enable dropbear
systemctl restart dropbear
ok "Dropbear aktif di port 22, 109, 143."

# ── 7. Konfigurasi HAProxy (Multiplexing 443) ────────────
# HAProxy: 443 -> SNI domain -> Nginx (WS), selain itu -> Xray (tidak dipakai, fallback)
# Untuk kesederhanaan, kita hanya pakai Nginx di 80 dan Xray di backend.
# Menu tidak bergantung pada HAProxy, jadi kita skip dulu agar tidak konflik.
info "Skip HAProxy (opsional, menu tetap jalan tanpa ini)."

# ── 8. Install SlowDNS (dnstt-server) ────────────────────
info "Install SlowDNS (dnstt-server)..."
# Download binary dnstt untuk x86_64
wget -q https://github.com/Mygod/dnstt/releases/latest/download/dnstt-server-linux-amd64 -O /usr/local/bin/dnstt-server || {
  info "Gagal download dnstt, SlowDNS dilewati."
}
if [ -f /usr/local/bin/dnstt-server ]; then
  chmod +x /usr/local/bin/dnstt-server
  # Generate key
  cd /etc/slowdns
  /usr/local/bin/dnstt-server -gen-key -privkey-file server.key -pubkey-file server.pub 2>/dev/null || true
  cd - >/dev/null
  ok "dnstt-server terinstall."
else
  info "dnstt-server tidak tersedia, menu SlowDNS akan error jika dipakai."
fi

# ── 9. Install Menu (copy dari /root/menu jika ada) ─────
if [ -f /root/menu ]; then
  cp /root/menu /usr/local/bin/menu
  chmod +x /usr/local/bin/menu
  ok "Menu di-copy dari /root/menu."
else
  info "File /root/menu tidak ditemukan. Pastikan kamu sudah menyimpan menu v6.4 di sana."
  info "Menu TIDAK terinstall otomatis. Copy manual nanti."
fi

# ── 10. Selesai ─────────────────────────────────────────
echo ""
echo -e "${GRN}══════════════════════════════════════════════════${R}"
echo -e "${GRN}  SETUP SELESAI${R}"
echo -e "${GRN}══════════════════════════════════════════════════${R}"
echo -e " Domain      : ${CYN}$DOMAIN${R}"
echo -e " Xray        : VLESS(:10001) Trojan(:10002) VMess(:10003)"
echo -e " Nginx       : Reverse proxy WS di port 80"
echo -e " Dropbear    : Port 22, 109, 143"
echo -e " SlowDNS     : /etc/slowdns/ (jika tersedia)"
echo -e ""
echo -e " ${CYN}Langkah selanjutnya:${R}"
echo -e " 1. Pastikan /root/menu sudah ada (menu v6.4)"
echo -e " 2. Jalankan: ${GRN}cp /root/menu /usr/local/bin/menu && chmod +x /usr/local/bin/menu${R}"
echo -e " 3. Ketik: ${GRN}menu${R}"
echo -e "══════════════════════════════════════════════════${R}"
SETUPEOF

chmod +x /root/setup.sh

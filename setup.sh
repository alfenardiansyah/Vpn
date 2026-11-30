#!/bin/bash
# SETUP AUTOINSTALLER v6.6  (untuk VPS BARU, Ubuntu 22.04/24.04)
# Jalankan:  bash setup.sh
# PERINGATAN: script ini menimpa config Xray, Dropbear, dan Nginx.
RED='\033[1;31m'; GRN='\033[1;32m'; YLW='\033[1;33m'; CYN='\033[1;36m'; R='\033[0m'
export DEBIAN_FRONTEND=noninteractive

# Lokasi paket di GitHub (ubah jika nama repo/branch berbeda)
REPO="alfenardiansyah/VPN"
BRANCH="main"
ZIP_URL="https://raw.githubusercontent.com/$REPO/$BRANCH/alfen-autoscript.zip"

[[ $EUID -ne 0 ]] && { echo "Jalankan sebagai root!"; exit 1; }

# Pengaman: VPS yang sudah terpasang tidak ditimpa tanpa konfirmasi
if [ -f /etc/xray/domain ] && [ -f /usr/local/etc/xray/config.json ]; then
  echo -e "${YLW}VPS ini SUDAH terpasang. Menjalankan setup lagi akan MENIMPA config Xray,"
  echo -e "Nginx, dan Dropbear (akun VLESS/Trojan/VMess di config akan hilang).${R}"
  echo -e "Untuk memperbarui script saja, gunakan:  bash install.sh  (dari folder alfen-autoscript)"
  read -rp "Ketik YA (huruf besar) untuk tetap melanjutkan: " ans
  [ "$ans" = "YA" ] || { echo "Dibatalkan."; exit 1; }
fi

clear
echo -e "${CYN}=========================================${R}"
echo -e "${CYN}       INSTALLER VPS VPN OTOMATIS        ${R}"
echo -e "${CYN}=========================================${R}"
read -rp "Masukkan Domain VPS (contoh: vpn.domain.com): " DOMAIN
[[ "$DOMAIN" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?\.[A-Za-z]{2,}$ ]] || { echo "Domain tidak valid!"; exit 1; }

# Domain harus sudah mengarah ke VPS ini (dibutuhkan untuk sertifikat)
MYIP=$(curl -s4 --max-time 5 ifconfig.me)
DIP=$(getent ahostsv4 "$DOMAIN" | awk '{print $1; exit}')
if [ -z "$DIP" ] || [ "$DIP" != "$MYIP" ]; then
  echo -e "${YLW}Domain $DOMAIN mengarah ke '${DIP:-belum ada}', IP VPS ini '$MYIP'.${R}"
  echo -e "${YLW}Sertifikat (port 443) akan gagal sampai record A domain mengarah ke VPS ini.${R}"
  read -rp "Lanjut tetap? (y/n): " c; [[ "$c" =~ ^[Yy] ]] || exit 1
fi

echo -e "\n${GRN}[1/7] Install dependensi...${R}"
apt-get update -y
apt-get install -y curl wget jq unzip net-tools lsb-release python3 dropbear nginx certbot uuid-runtime cron logrotate dnsutils || { echo -e "${RED}Instalasi paket gagal.${R}"; exit 1; }

echo -e "\n${GRN}[2/7] Download paket dari GitHub...${R}"
rm -rf /root/alfen-autoscript /tmp/alfen.zip
wget -q -O /tmp/alfen.zip "$ZIP_URL" || { echo -e "${RED}Gagal download $ZIP_URL${R}"; exit 1; }
unzip -oq /tmp/alfen.zip -d /root || { echo -e "${RED}File zip rusak.${R}"; exit 1; }
[ -f /root/alfen-autoscript/install.sh ] || { echo -e "${RED}install.sh tidak ada di zip.${R}"; exit 1; }

echo -e "\n${GRN}[3/7] Setup direktori...${R}"
mkdir -p /etc/xray /etc/tunnel /etc/slowdns /etc/alfen /var/log
echo "$DOMAIN" > /etc/xray/domain
echo "ns.$DOMAIN" > /etc/slowdns/ns
touch /var/log/tunnel-menu.log /etc/tunnel/vless.db /etc/tunnel/trojan.db /etc/tunnel/vmess.db

echo -e "\n${GRN}[4/7] Install Xray-core...${R}"
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install -u root
cat > /usr/local/etc/xray/config.json <<'XRAYEOF'
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    { "port": 10001, "listen": "127.0.0.1", "protocol": "vless", "settings": { "clients": [], "decryption": "none" }, "streamSettings": { "network": "ws", "wsSettings": { "path": "/vless" } }, "tag": "vless" },
    { "port": 10002, "listen": "127.0.0.1", "protocol": "trojan", "settings": { "clients": [] }, "streamSettings": { "network": "ws", "wsSettings": { "path": "/trojan" } }, "tag": "trojan" },
    { "port": 10003, "listen": "127.0.0.1", "protocol": "vmess", "settings": { "clients": [] }, "streamSettings": { "network": "ws", "wsSettings": { "path": "/vmess" } }, "tag": "vmess" }
  ],
  "outbounds": [{ "protocol": "freedom", "tag": "direct" }, { "protocol": "blackhole", "tag": "block" }]
}
XRAYEOF
systemctl enable xray && systemctl restart xray

echo -e "\n${GRN}[5/7] Setup Dropbear (port 143 dan 109)...${R}"
# Port 22 sengaja tidak dipakai Dropbear: itu milik OpenSSH (target SlowDNS)
cat > /etc/default/dropbear <<'DROPBEAREOF'
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 109"
DROPBEAR_BANNER="/etc/issue.net"
DROPBEAR_RECEIVE_WINDOW=65536
DROPBEAREOF
systemctl enable dropbear && systemctl restart dropbear

echo -e "\n${GRN}[6/7] Sertifikat TLS (port 443)...${R}"
rm -f /etc/nginx/sites-enabled/default
if [ ! -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ]; then
  systemctl stop nginx 2>/dev/null
  certbot certonly --standalone -d "$DOMAIN" --agree-tos --register-unsafely-without-email --non-interactive \
    --pre-hook "systemctl stop nginx" --post-hook "systemctl start nginx" \
    || echo -e "${YLW}Sertifikat gagal. Port 443 tidak aktif. Perbaiki DNS lalu jalankan: bash /root/alfen-autoscript/install.sh${R}"
fi

echo -e "\n${GRN}[7/7] Pasang menu, Nginx, SSH-WS, batas login & kuota...${R}"
bash /root/alfen-autoscript/install.sh
systemctl enable nginx; systemctl restart nginx

clear
echo -e "${GRN}=========================================${R}"
echo -e "${GRN}           SETUP SELESAI!                ${R}"
echo -e "${GRN}=========================================${R}"
echo -e " Domain  : $DOMAIN"
echo -e " Port    : 80 (WS), 443 (WS TLS), Dropbear 143/109"
echo -e " Menu    : ketik ${CYN}menu${R}"
echo -e ""
echo -e " ${YLW}Catatan:${R} SlowDNS (dnstt) belum dipasang oleh setup ini."
echo -e "${GRN}=========================================${R}"

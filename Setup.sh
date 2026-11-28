cat > /root/setup.sh << 'EOF'
#!/bin/bash
# SETUP AUTOINSTALLER v6.4
RED='\033[1;31m'; GRN='\033[1;32m'; CYN='\033[1;36m'; R='\033[0m'
[[ $EUID -ne 0 ]] && { echo "Jalankan sebagai root!"; exit 1; }

clear
echo -e "${CYN}=========================================${R}"
echo -e "${CYN}       INSTALLER VPS VPN OTOMATIS        ${R}"
echo -e "${CYN}=========================================${R}"
read -p "Masukkan Domain VPS (contoh: vpn.domain.com): " DOMAIN
[[ -z "$DOMAIN" ]] && { echo "Domain wajib diisi!"; exit 1; }

echo -e "\n${GRN}[1/5] Update & Install Dependensi...${R}"
apt update -y && apt upgrade -y
apt install -y curl wget jq unzip net-tools lsb-release python3 dropbear nginx certbot uuid-runtime cron

echo -e "\n${GRN}[2/5] Setup Direktori...${R}"
mkdir -p /etc/xray /etc/tunnel /etc/slowdns /var/log
echo "$DOMAIN" > /etc/xray/domain
echo "ns.$DOMAIN" > /etc/slowdns/ns
touch /var/log/tunnel-menu.log /etc/tunnel/vless.db /etc/tunnel/trojan.db /etc/tunnel/vmess.db

echo -e "\n${GRN}[3/5] Install Xray-core...${R}"
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install -u root

echo -e "\n${GRN}[4/5] Membuat Config Xray (3 Inbound)...${R}"
cat > /usr/local/etc/xray/config.json << XRAYEOF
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

echo -e "\n${GRN}[5/5] Setup Nginx & Dropbear...${R}"
cat > /etc/nginx/sites-available/tunnel << NGINXEOF
server {
    listen 80;
    server_name $DOMAIN;
    location /vless { proxy_pass http://127.0.0.1:10001; proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host \$host; }
    location /trojan { proxy_pass http://127.0.0.1:10002; proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host \$host; }
    location /vmess { proxy_pass http://127.0.0.1:10003; proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host \$host; }
    location / { return 404; }
}
NGINXEOF
ln -sf /etc/nginx/sites-available/tunnel /etc/nginx/sites-enabled/tunnel
rm -f /etc/nginx/sites-enabled/default
systemctl restart nginx

cat > /etc/default/dropbear << DROPBEAREOF
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 109 -p 143 -p 22"
DROPBEAR_BANNER="/etc/issue.net"
DROPBEAR_RECEIVE_WINDOW=65536
DROPBEAREOF
systemctl enable dropbear && systemctl restart dropbear

# Auto Download Menu dari GitHub
echo -e "\n${GRN}[+] Mendownload Menu dari GitHub...${R}"
wget -q -O /usr/local/bin/menu https://raw.githubusercontent.com/alfenardiansyah/Vpn/main/Menu.sh
chmod +x /usr/local/bin/menu

clear
echo -e "${GRN}=========================================${R}"
echo -e "${GRN}           SETUP SELESAI!                ${R}"
echo -e "${GRN}=========================================${R}"
echo -e " Domain  : $DOMAIN"
echo -e " Status  : Xray, Nginx, Dropbear AKTIF"
echo -e " Menu    : Berhasil didownload"
echo -e ""
echo -e " Silakan ketik perintah: ${CYN}menu${R} untuk memulai."
echo -e "${GRN}=========================================${R}"
EOF

bash /root/setup.sh

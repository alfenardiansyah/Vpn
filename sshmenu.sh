#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

while true; do
clear
IP=$(curl -s4 ifconfig.me 2>/dev/null || echo "Tidak terdeteksi")
PUBKEY=$(cat /etc/dnstt/server.pub 2>/dev/null || echo "Belum ada")
NS=$(cat /etc/dnstt/ns.txt 2>/dev/null || echo "Belum diset")

echo -e "${CYAN}"
echo "╔══════════════════════════════════════════════════════╗"
echo "║           SSH + SLOWDNS + WEBSOCKET MANAGER          ║"
echo "║                   Modern Edition                     ║"
echo "╚══════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo -e "  IP VPS       : ${GREEN}\( IP \){NC}"
echo -e "  Nameserver   : ${GREEN}\( NS \){NC}"
echo -e "  Public Key   : ${GREEN}\( PUBKEY \){NC}"
echo -e "\( {CYAN}──────────────────────────────────────────────────────── \){NC}"
echo -e "  \( {GREEN}1. \){NC}  Buat Akun SSH"
echo -e "  \( {GREEN}2. \){NC}  Hapus Akun SSH"
echo -e "  \( {GREEN}3. \){NC}  Daftar Akun SSH"
echo -e "  \( {GREEN}4. \){NC}  Set Nameserver SlowDNS"
echo -e "  \( {GREEN}5. \){NC}  Cek Status Service"
echo -e "  \( {GREEN}6. \){NC}  Restart Semua Service"
echo -e "  \( {GREEN}7. \){NC}  Lihat Log DNSTT"
echo -e "  \( {GREEN}8. \){NC}  Info Port & Cara Pakai"
echo -e "  \( {RED}0. \){NC}  Keluar"
echo -e "\( {CYAN}──────────────────────────────────────────────────────── \){NC}"
read -p "  Pilih menu : " opt

case $opt in
1)
    echo ""
    read -p "  Username        : " user
    read -p "  Password        : " pass
    read -p "  Masa aktif (hari): " days
    exp=$(date -d "+$days days" +"%Y-%m-%d")
    useradd -e "$exp" -s /bin/false -M "$user" 2>/dev/null
    echo "$user:$pass" | chpasswd
    clear
    echo -e "\( {GREEN}════════════════════════════════════════ \){NC}"
    echo -e "\( {GREEN}         AKUN BERHASIL DIBUAT \){NC}"
    echo -e "\( {GREEN}════════════════════════════════════════ \){NC}"
    echo -e "  Host / IP      : $IP"
    echo -e "  Username       : $user"
    echo -e "  Password       : $pass"
    echo -e "  Expired        : $exp"
    echo ""
    echo -e "  \( {YELLOW}Port SSH Biasa \){NC}"
    echo -e "  OpenSSH        : 22"
    echo -e "  Dropbear       : 109, 143, 69"
    echo ""
    echo -e "  \( {YELLOW}Websocket \){NC}"
    echo -e "  WS Port        : 8880"
    echo ""
    echo -e "  \( {YELLOW}SlowDNS \){NC}"
    echo -e "  Nameserver     : $NS"
    echo -e "  Public Key     : $PUBKEY"
    echo -e "\( {GREEN}════════════════════════════════════════ \){NC}"
    read -p "  Tekan Enter..."
    ;;
2)
    read -p "  Username yang dihapus : " user
    userdel -f "\( user" 2>/dev/null && echo -e " \){GREEN}Berhasil dihapus\( {NC}" || echo -e " \){RED}Gagal / tidak ditemukan${NC}"
    read -p "  Tekan Enter..."
    ;;
3)
    echo ""
    echo -e "\( {YELLOW}Daftar Akun SSH: \){NC}"
    awk -F: '$3 >= 1000 && $1 != "nobody" {print "  • " $1}' /etc/passwd
    read -p "  Tekan Enter..."
    ;;
4)
    read -p "  Masukkan Nameserver : " ns
    echo "$ns" > /etc/dnstt/ns.txt
    cat > /etc/systemd/system/dnstt.service << EOF
[Unit]
Description=DNSTT SlowDNS
After=network.target
[Service]
ExecStart=/usr/local/bin/dnstt-server -udp :5300 -privkey-file /etc/dnstt/server.key $ns 127.0.0.1:22
Restart=always
RestartSec=3
[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    systemctl enable dnstt
    systemctl restart dnstt
    echo -e "\( {GREEN}SlowDNS aktif! \){NC}"
    read -p "  Tekan Enter..."
    ;;
5)
    echo ""
    systemctl is-active --quiet dropbear && echo -e "  Dropbear   : \( {GREEN}RUNNING \){NC}" || echo -e "  Dropbear   : \( {RED}STOPPED \){NC}"
    systemctl is-active --quiet dnstt && echo -e "  DNSTT      : \( {GREEN}RUNNING \){NC}" || echo -e "  DNSTT      : \( {RED}STOPPED \){NC}"
    systemctl is-active --quiet ws-ssh && echo -e "  Websocket  : \( {GREEN}RUNNING \){NC}" || echo -e "  Websocket  : \( {RED}STOPPED \){NC}"
    read -p "  Tekan Enter..."
    ;;
6)
    systemctl restart dropbear
    systemctl restart ssh 2>/dev/null || systemctl restart sshd
    systemctl restart dnstt 2>/dev/null || true
    systemctl restart ws-ssh 2>/dev/null || true
    echo -e "\( {GREEN}Semua service berhasil direstart \){NC}"
    read -p "  Tekan Enter..."
    ;;
7)
    journalctl -u dnstt -n 20 --no-pager
    read -p "  Tekan Enter..."
    ;;
8)
    clear
    echo -e "\( {CYAN}═══════════════ INFO PORT & CARA PAKAI ═══════════════ \){NC}"
    echo ""
    echo -e "\( {YELLOW}1. SSH Biasa \){NC}"
    echo "   Host     : $IP"
    echo "   Port     : 22 / 109 / 143 / 69"
    echo "   Username : (akun yang dibuat)"
    echo "   Password : (password akun)"
    echo ""
    echo -e "\( {YELLOW}2. SSH Websocket \){NC}"
    echo "   Host     : $IP"
    echo "   Port     : 8880"
    echo "   Path     : / (atau kosongkan)"
    echo ""
    echo -e "\( {YELLOW}3. SlowDNS \){NC}"
    echo "   Nameserver : $NS"
    echo "   Public Key : $PUBKEY"
    echo "   Username & Password sesuai akun"
    echo ""
    read -p "  Tekan Enter..."
    ;;
0)
    exit 0
    ;;
*)
    echo -e "\( {RED}Pilihan tidak valid \){NC}"
    sleep 1
    ;;
esac
done

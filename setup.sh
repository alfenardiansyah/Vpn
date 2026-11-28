#!/bin/bash
# ==================================================
#          SSH + SLOWDNS + WEBSOCKET INSTALLER
#                  Modern Edition
# ==================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
NC='\033[0m'

clear
echo -e "${CYAN}"
cat << "BANNER"
╔══════════════════════════════════════════════════════╗
║                                                      ║
║          SSH + SLOWDNS + WEBSOCKET                   ║
║                 Modern Edition                       ║
║                                                      ║
╚══════════════════════════════════════════════════════╝
BANNER
echo -e "${NC}"

# Cek root
if [[ $EUID -ne 0 ]]; then
   echo -e "\( {RED}Jalankan script ini sebagai root! \){NC}"
   exit 1
fi

echo -e "\( {YELLOW}[1/6] Update sistem & install paket... \){NC}"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y curl wget dropbear iptables iptables-persistent net-tools python3 python3-pip stunnel4

echo -e "\( {YELLOW}[2/6] Konfigurasi OpenSSH & Dropbear... \){NC}"
sed -i 's/#Port 22/Port 22/' /etc/ssh/sshd_config
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart ssh 2>/dev/null || systemctl restart sshd

cat > /etc/default/dropbear << EOF
NO_START=0
DROPBEAR_PORT=143
DROPBEAR_EXTRA_ARGS="-p 109 -p 69"
DROPBEAR_BANNER=""
DROPBEAR_RECEIVE_WINDOW=65536
EOF
systemctl enable dropbear
systemctl restart dropbear

echo -e "\( {YELLOW}[3/6] Install DNSTT (SlowDNS)... \){NC}"
mkdir -p /etc/dnstt
ARCH=$(uname -m)
case $ARCH in
    x86_64)  DNSTT_BIN="dnstt-server-linux-amd64" ;;
    aarch64) DNSTT_BIN="dnstt-server-linux-arm64" ;;
    *) echo -e "\( {RED}Arsitektur tidak didukung \){NC}"; exit 1 ;;
esac

wget -qO /usr/local/bin/dnstt-server "https://dnstt.network/$DNSTT_BIN"
chmod +x /usr/local/bin/dnstt-server

if [[ ! -f /etc/dnstt/server.key ]]; then
    /usr/local/bin/dnstt-server -gen-key -privkey-file /etc/dnstt/server.key -pubkey-file /etc/dnstt/server.pub
fi

# Firewall
iptables -I INPUT -p udp --dport 5300 -j ACCEPT 2>/dev/null || true
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300 2>/dev/null || true
netfilter-persistent save >/dev/null 2>&1

echo -e "\( {YELLOW}[4/6] Setup Websocket... \){NC}"
# Simple websocket proxy menggunakan python (ringan)
cat > /usr/local/bin/ws-proxy.py << 'PY'
#!/usr/bin/env python3
import asyncio, websockets, socket, sys

async def handle(websocket, path):
    try:
        target = ("127.0.0.1", 22)
        reader, writer = await asyncio.open_connection(*target)
        async def client_to_server():
            async for message in websocket:
                writer.write(message)
                await writer.drain()
        async def server_to_client():
            while True:
                data = await reader.read(4096)
                if not data: break
                await websocket.send(data)
        await asyncio.gather(client_to_server(), server_to_client())
    except: pass

start_server = websockets.serve(handle, "0.0.0.0", 8880)
asyncio.get_event_loop().run_until_complete(start_server)
asyncio.get_event_loop().run_forever()
PY
chmod +x /usr/local/bin/ws-proxy.py
pip3 install websockets -q

# Systemd untuk websocket
cat > /etc/systemd/system/ws-ssh.service << EOF
[Unit]
Description=SSH Websocket Proxy
After=network.target

[Service]
ExecStart=/usr/bin/python3 /usr/local/bin/ws-proxy.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable ws-ssh
systemctl restart ws-ssh

echo -e "\( {YELLOW}[5/6] Membuat Menu... \){NC}"
cat > /usr/local/bin/sshmenu << 'MENU'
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
MENU

chmod +x /usr/local/bin/sshmenu

echo -e "\( {YELLOW}[6/6] Selesai! \){NC}"
echo ""
echo -e "\( {GREEN}╔══════════════════════════════════════════════════════╗ \){NC}"
echo -e "\( {GREEN}║              INSTALASI BERHASIL!                     ║ \){NC}"
echo -e "\( {GREEN}╚══════════════════════════════════════════════════════╝ \){NC}"
echo ""
echo -e "  Ketik \( {CYAN}sshmenu \){NC} untuk membuka panel."
echo ""

#!/bin/bash
set -e

mkdir -p /etc/xray /etc/slowdns /usr/local/bin
echo "art99.my.id" > /etc/xray/domain
echo "ns.art99.my.id" > /etc/slowdns/ns

apt update -y && apt upgrade -y
apt install -y curl wget socat net-tools unzip jq iptables-persistent

iptables -I INPUT -p tcp --dport 22 -j ACCEPT
iptables -I INPUT -p tcp --dport 80 -j ACCEPT
iptables -I INPUT -p tcp --dport 443 -j ACCEPT
iptables -I INPUT -p udp --dport 53 -j ACCEPT
iptables -I INPUT -p udp --dport 5300 -j ACCEPT
iptables -t nat -I PREROUTING -p udp --dport 53 -j REDIRECT --to-ports 5300
netfilter-persistent save

bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
systemctl enable --now xray

wget -qO /usr/local/bin/menu https://raw.githubusercontent.com/alfenardiansyah/Vpn/main/menu.sh
chmod +x /usr/local/bin/menu

echo "Instalasi dasar & Xray selesai. Ketik 'menu' untuk membuka panel."

#!/bin/bash
C='\033[1;36m'
P='\033[1;35m'
G='\033[1;32m'
Y='\033[1;33m'
W='\033[1;37m'
R='\033[1;31m'
N='\033[0m'

ISP=$(curl -s ipinfo.io/org 2>/dev/null | cut -d' ' -f2- || echo "Tencent Building, Kejizhongyi Avenue")
CITY=$(curl -s ipinfo.io/city 2>/dev/null || echo "Singapore")
OS=$(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)
RAM=$(free -m | awk 'NR==2{printf "%s MB", $2}')
IP=$(curl -4 -s ifconfig.me || echo "43.128.80.5")
DOM=$(cat /etc/xray/domain 2>/dev/null || echo "art99.my.id")
NS=$(cat /etc/slowdns/ns 2>/dev/null || echo "ns.art99.my.id")

st_ssh=$(systemctl is-active --quiet ssh && echo -e "${G}ON ${N}" || echo -e "${R}OFF${N}")
st_dns=$(systemctl is-active --quiet dnstt-server && echo -e "${G}ON ${N}" || echo -e "${R}OFF${N}")
st_xray=$(systemctl is-active --quiet xray && echo -e "${G}ON ${N}" || echo -e "${R}OFF${N}")

mkdir -p /etc/tunnel
DB_VLESS="/etc/tunnel/vless.db"
DB_TROJAN="/etc/tunnel/trojan.db"
touch "$DB_VLESS" "$DB_TROJAN"

c_ssh=$(awk -F: '$3 >= 1000 && $1 != "nobody" {count++} END {print count+0}' /etc/passwd)
c_vless=$(wc -l < "$DB_VLESS")
c_trojan=$(wc -l < "$DB_TROJAN")

clear
echo -e "${P}╔════════════════════════════════════════════════════════╗${N}"
echo -e "${P}║${C} ISP     ${W}= ${Y}$(printf '%-44s' "$ISP")${P}║${N}"
echo -e "${P}║${C} OS      ${W}= ${Y}$(printf '%-44s' "$OS")${P}║${N}"
echo -e "${P}║${C} RAM     ${W}= ${Y}$(printf '%-44s' "$RAM")${P}║${N}"
echo -e "${P}║${C} CITY    ${W}= ${Y}$(printf '%-44s' "$CITY")${P}║${N}"
echo -e "${P}║${C} IP VPS  ${W}= ${Y}$(printf '%-44s' "$IP")${P}║${N}"
echo -e "${P}║${C} DOMAIN  ${W}= ${Y}$(printf '%-44s' "$DOM")${P}║${N}"
echo -e "${P}║${C} NS DNS  ${W}= ${Y}$(printf '%-44s' "$NS")${P}║${N}"
echo -e "${P}╚════════════════════════════════════════════════════════╝${N}"
echo -e "${C}┌──────────────────┬───────────────────┬─────────────────┐${N}"
echo -e "${C}│${W}   SSH : $st_ssh      ${C}│${W}  SLOWDNS : $st_dns    ${C}│${W}   XRAY : $st_xray    ${C}│${N}"
echo -e "${C}└──────────────────┴───────────────────┴─────────────────┘${N}"
echo -e "${P}═════════════════════${C}[ ${W}MAIN MENU ${C}]${P}════════════════════════${N}"
echo -e "${P}┌──────────────────┬───────────────────┬─────────────────┐${N}"
echo -e "${P}│${Y}[01]${W} SSH MENU      ${P}│${Y}[07]${W} DEL ALL EXP   ${P}│${Y}[13]${W} SETTINGS    ${P}│${N}"
echo -e "${P}│${Y}[02]${W} SLOWDNS MENU  ${P}│${Y}[08]${W} BANDWIDTH     ${P}│${Y}[14]${W} AUTO REBOOT ${P}│${N}"
echo -e "${P}│${Y}[03]${W} VLESS MENU    ${P}│${Y}[09]${W} INFO PORT     ${P}│${Y}[15]${W} RESTART     ${P}│${N}"
echo -e "${P}│${Y}[04]${W} TROJAN MENU   ${P}│${Y}[10]${W} SPEEDTEST     ${P}│${Y}[16]${W} DOMAIN      ${P}│${N}"
echo -e "${P}│${Y}[05]${W} CEK LOGIN     ${P}│${Y}[11]${W} RUNNING       ${P}│${Y}[17]${W} CERT SSL    ${P}│${N}"
echo -e "${P}│${Y}[06]${W} LIST AKUN     ${P}│${Y}[12]${W} LOG DNSTT     ${P}│${Y}[18]${W} CLEAR CACHE ${P}│${N}"
echo -e "${P}└──────────────────┴───────────────────┴─────────────────┘${N}"
echo -e "          ${Y}SSH = ${W}$c_ssh    ${Y}VLESS = ${W}$c_vless    ${Y}TROJAN = ${W}$c_trojan${N}"
echo -e "${G}╔════════════════════════════════════════════════════════╗${N}"
echo -e "${G}║${C} Version       ${W}= ${Y}V3.0 - ALFEN TUNNEL                    ${G}║${N}"
echo -e "${G}║${C} User          ${W}= ${Y}Alfen-VPS848                           ${G}║${N}"
echo -e "${G}║${C} Script Status ${W}= ${G}$(date +%Y-%m-%d) (Active)                    ${G}║${N}"
echo -e "${G}╚════════════════════════════════════════════════════════╝${N}"
read -p " Select menu : " opt

case $opt in
  1|01)
    read -p " Username : " u
    read -p " Password : " p
    read -p " Masa aktif (hari) : " d
    exp=$(date -d "+$d days" +%Y-%m-%d)
    useradd -e "$exp" -M -s /bin/false "$u" && echo "$u:$p" | chpasswd
    echo -e "\n${G}Akun SSH $u aktif sampai $exp${N}"
    ;;
  2|02)
    echo -e "${C}NS     :${W} $NS"
    echo -e "${C}PubKey :${W} $(cat /etc/slowdns/server.pub 2>/dev/null || echo 'Belum terpasang')"
    ;;
  3|03)
    read -p " Nama Akun : " nama
    read -p " Masa aktif (hari) : " hari
    uuid=$(cat /proc/sys/kernel/random/uuid)
    exp=$(date -d "+$hari days" +%Y-%m-%d)
    echo "$nama | $uuid | $exp" >> "$DB_VLESS"

    echo ""
    echo "𝘼𝘾𝘾𝙊𝙐𝙉𝙏 𝘾𝙍𝙀𝘼𝙏𝙀𝘿 - 𝗩𝗟𝗘𝗦𝗦"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔹 User: $nama"
    echo "🔹 Host: $DOM"
    echo "🔹 IP VPS: $IP"
    echo "🔹 CITY: $CITY"
    echo "🔹 ISP: $ISP"
    echo "🔹 UUID: $uuid"
    echo "🔹 Port TLS: 443, 8443"
    echo "🔹 Port HTTP: 80, 8080"
    echo "🔹 Port Any: 2052, 2053, 8880"
    echo "🔹 Network: ws,grpc,upgrade"
    echo "🔹 gRPC Path: vless"
    echo "🔹 WS Path: /vless"
    echo "🔹 Multi Path: /yourbug/vless"
    echo "🔹 Upgrade Path: /upvless"
    echo "🔹 Expired: $exp ($hari hari)"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 HTTPS:"
    echo "vless://${uuid}@${DOM}:443?path=/vless&security=tls&encryption=none&host=${DOM}&type=ws&sni=${DOM}#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 HTTP:"
    echo "vless://${uuid}@${DOM}:80?path=/vless&security=none&encryption=none&host=${DOM}&type=ws#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 GRPC:"
    echo "vless://${uuid}@${DOM}:443?mode=gun&security=tls&encryption=none&type=grpc&serviceName=vless&sni=${DOM}#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 HTTPS UPGRADE:"
    echo "vless://${uuid}@${DOM}:443?path=/upvless&security=tls&encryption=none&host=${DOM}&type=httpupgrade&sni=${DOM}#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 HTTP UPGRADE:"
    echo "vless://${uuid}@${DOM}:80?path=/upvless&security=none&encryption=none&host=${DOM}&type=httpupgrade#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    ;;
  4|04)
    read -p " Nama Akun : " nama
    read -p " Masa aktif (hari) : " hari
    pw=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
    exp=$(date -d "+$hari days" +%Y-%m-%d)
    echo "$nama | $pw | $exp" >> "$DB_TROJAN"

    echo ""
    echo "𝘼𝘾𝘾𝙊𝙐𝙉𝙏 𝘾𝙍𝙀𝘼𝙏𝙀𝘿 - 𝗧𝗥𝗢𝗝𝗔𝗡"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔹 User: $nama"
    echo "🔹 Host: $DOM"
    echo "🔹 IP VPS: $IP"
    echo "🔹 CITY: $CITY"
    echo "🔹 ISP: $ISP"
    echo "🔹 Password: $pw"
    echo "🔹 Port TLS: 443, 8443"
    echo "🔹 Port HTTP: 80, 8080"
    echo "🔹 Port Any: 2052, 2053, 8880"
    echo "🔹 Network: ws,grpc,upgrade"
    echo "🔹 gRPC Path: trojan"
    echo "🔹 WS Path: /trojan"
    echo "🔹 Upgrade Path: /uptrojan"
    echo "🔹 Expired: $exp ($hari hari)"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 HTTPS:"
    echo "trojan://${pw}@${DOM}:443?path=/trojan&security=tls&type=ws&host=${DOM}&sni=${DOM}#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 GRPC:"
    echo "trojan://${pw}@${DOM}:443?mode=gun&security=tls&type=grpc&serviceName=trojan&sni=${DOM}#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🔗 HTTPS UPGRADE:"
    echo "trojan://${pw}@${DOM}:443?path=/uptrojan&security=tls&type=httpupgrade&host=${DOM}&sni=${DOM}#${nama}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    ;;
  6|06)
    echo -e "\n${C}--- SSH ---${N}"
    awk -F: '$3 >= 1000 && $1 != "nobody" {print " - " $1}' /etc/passwd
    echo -e "\n${C}--- VLESS ---${N}"
    cat "$DB_VLESS"
    echo -e "\n${C}--- TROJAN ---${N}"
    cat "$DB_TROJAN"
    ;;
  9|09)
    ss -tulnp | grep -E ':22|:80|:443|:53|:5300'
    ;;
  11)
    for s in ssh dnstt-server xray; do
      systemctl is-active --quiet "$s" && echo -e "$s : ${G}ON${N}" || echo -e "$s : ${R}OFF${N}"
    done
    ;;
  12)
    journalctl -u dnstt-server -n 20 --no-pager
    ;;
  15)
    systemctl restart ssh dnstt-server xray 2>/dev/null
    echo -e "${G}Semua service direstart.${N}"
    ;;
  16)
    mkdir -p /etc/xray /etc/slowdns
    read -p " Domain baru : " nd
    read -p " NS SlowDNS  : " nn
    [ -n "$nd" ] && echo "$nd" > /etc/xray/domain
    [ -n "$nn" ] && echo "$nn" > /etc/slowdns/ns
    echo -e "${G}Tersimpan.${N}"
    ;;
  18)
    sync; echo 3 > /proc/sys/vm/drop_caches
    echo -e "${G}Cache RAM dibersihkan.${N}"
    ;;
  *)
    echo -e "${Y}Menu $opt belum diaktifkan.${N}"
    ;;
esac

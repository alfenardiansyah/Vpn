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
PUB=$(cat /etc/slowdns/server.pub 2>/dev/null || echo "Belum terpasang")

st_ssh=$(systemctl is-active --quiet ssh && echo -e "${G}ON ${N}" || echo -e "${R}OFF${N}")
st_dns=$(systemctl is-active --quiet dnstt-server && echo -e "${G}ON ${N}" || echo -e "${R}OFF${N}")
st_xray=$(systemctl is-active --quiet xray && echo -e "${G}ON ${N}" || echo -e "${R}OFF${N}")

mkdir -p /etc/tunnel /usr/local/bin
DB_VLESS="/etc/tunnel/vless.db"
DB_TROJAN="/etc/tunnel/trojan.db"
XRAY_CFG="/usr/local/etc/xray/config.json"
LAST_ACC="/root/last_account.txt"
touch "$DB_VLESS" "$DB_TROJAN" "$LAST_ACC"

if [ ! -f /usr/local/bin/salin ]; then
  cat <<'SALIN_EOF' > /usr/local/bin/salin
#!/bin/bash
clear
cat /root/last_account.txt 2>/dev/null || echo "Belum ada akun tersimpan."
SALIN_EOF
  chmod +x /usr/local/bin/salin
fi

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
echo -e "${P}│${Y}[01]${W} SSH MENU      ${P}│${Y}[07]${W} DEL ALL EXP   ${P}│${Y}[13]${W} DEL AKUN      ${P}│${N}"
echo -e "${P}│${Y}[02]${W} SLOWDNS MENU  ${P}│${Y}[08]${W} BANDWIDTH     ${P}│${Y}[14]${W} AUTO REBOOT   ${P}│${N}"
echo -e "${P}│${Y}[03]${W} VLESS MENU    ${P}│${Y}[09]${W} INFO PORT     ${P}│${Y}[15]${W} RESTART       ${P}│${N}"
echo -e "${P}│${Y}[04]${W} TROJAN MENU   ${P}│${Y}[10]${W} SPEEDTEST     ${P}│${Y}[16]${W} DOMAIN & NS   ${P}│${N}"
echo -e "${P}│${Y}[05]${W} CEK LOGIN     ${P}│${Y}[11]${W} RUNNING       ${P}│${Y}[17]${W} CERT SSL      ${P}│${N}"
echo -e "${P}│${Y}[06]${W} LIST AKUN     ${P}│${Y}[12]${W} LOG DNSTT     ${P}│${Y}[18]${W} CLEAR CACHE   ${P}│${N}"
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
    read -p " Masa aktif (hari) : " hari
    exp=$(date -d "+$hari days" +%Y-%m-%d)
    useradd -e "$exp" -M -s /bin/false "$u" && echo "$u:$p" | chpasswd

    cat <<ACC > "$LAST_ACC"
𝘼𝘾𝘾𝙊𝙐𝙉𝙏 𝘾𝙍𝙀𝘼𝙏𝙀𝘿 - 𝗦𝗦𝗛 / 𝗦𝗟𝗢𝗪𝗗𝗡𝗦
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔹 User: $u
🔹 Pass: $p
🔹 Host / IP: $IP
🔹 Domain: $DOM
🔹 NS SlowDNS: $NS
🔹 Public Key: $PUB
🔹 Port SSH: 22, 143
🔹 Port SlowDNS: 53, 5300
🔹 Expired: $exp ($hari hari)
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔗 Format SSH:
${IP}:22@${u}:${p}
━━━━━━━━━━━━━━━━━━━━━━━━━━━
ACC
    clear
    cat "$LAST_ACC"
    echo -e "${G}Tersimpan di $LAST_ACC (ketik 'salin' kapan saja untuk tampilkan ulang).${N}"
    ;;
  2|02)
    echo -e "\n${C}--- INFO SLOWDNS (DNSTT) ---${N}"
    echo -e " Domain     : ${Y}$DOM${N}"
    echo -e " Nameserver : ${Y}$NS${N}"
    echo -e " Public Key : ${G}$PUB${N}"
    echo -e " Port UDP   : ${W}53 (Redirect ke 5300)${N}"
    ;;
  3|03)
    read -p " Nama Akun : " nama
    read -p " Masa aktif (hari) : " hari
    uuid=$(cat /proc/sys/kernel/random/uuid)
    exp=$(date -d "+$hari days" +%Y-%m-%d)
    echo "$nama | $uuid | $exp" >> "$DB_VLESS"

    if [ -f "$XRAY_CFG" ]; then
      jq --arg id "$uuid" '.inbounds[0].settings.clients += [{"id": $id}]' "$XRAY_CFG" > /tmp/xray.tmp && mv /tmp/xray.tmp "$XRAY_CFG"
      systemctl restart xray
    fi

    cat <<ACC > "$LAST_ACC"
𝘼𝘾𝘾𝙊𝙐𝙉𝙏 𝘾𝙍𝙀𝘼𝙏𝙀𝘿 - 𝗩𝗟𝗘𝗦𝗦
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔹 User: $nama
🔹 Host: $DOM
🔹 IP VPS: $IP
🔹 CITY: $CITY
🔹 ISP: $ISP
🔹 UUID: $uuid
🔹 Port TLS: 443, 8443
🔹 Port HTTP: 80, 8080
🔹 Network: ws
🔹 WS Path: /vless
🔹 Expired: $exp ($hari hari)
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔗 HTTP (Port 80):
vless://${uuid}@${DOM}:80?path=/vless&security=none&encryption=none&host=${DOM}&type=ws#${nama}
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔗 HTTPS (Port 443):
vless://${uuid}@${DOM}:443?path=/vless&security=tls&encryption=none&host=${DOM}&type=ws&sni=${DOM}#${nama}
━━━━━━━━━━━━━━━━━━━━━━━━━━━
ACC
    clear
    cat "$LAST_ACC"
    echo -e "${G}Tersimpan di $LAST_ACC (ketik 'salin' kapan saja untuk tampilkan ulang).${N}"
    ;;
  4|04)
    read -p " Nama Akun : " nama
    read -p " Masa aktif (hari) : " hari
    pw=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 16)
    exp=$(date -d "+$hari days" +%Y-%m-%d)
    echo "$nama | $pw | $exp" >> "$DB_TROJAN"

    if [ -f "$XRAY_CFG" ]; then
      jq --arg pw "$pw" '.inbounds[1].settings.clients += [{"password": $pw}]' "$XRAY_CFG" > /tmp/xray.tmp && mv /tmp/xray.tmp "$XRAY_CFG"
      systemctl restart xray
    fi

    cat <<ACC > "$LAST_ACC"
𝘼𝘾𝘾𝙊𝙐𝙉𝙏 𝘾𝙍𝙀𝘼𝙏𝙀𝘿 - 𝗧𝗥𝗢𝗝𝗔𝗡
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔹 User: $nama
🔹 Host: $DOM
🔹 IP VPS: $IP
🔹 Password: $pw
🔹 Port HTTP: 8080
🔹 Port TLS: 443
🔹 WS Path: /trojan
🔹 Expired: $exp ($hari hari)
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔗 HTTP (Port 8080):
trojan://${pw}@${DOM}:8080?path=/trojan&security=none&type=ws&host=${DOM}#${nama}
━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔗 HTTPS (Port 443):
trojan://${pw}@${DOM}:443?path=/trojan&security=tls&type=ws&host=${DOM}&sni=${DOM}#${nama}
━━━━━━━━━━━━━━━━━━━━━━━━━━━
ACC
    clear
    cat "$LAST_ACC"
    echo -e "${G}Tersimpan di $LAST_ACC (ketik 'salin' kapan saja untuk tampilkan ulang).${N}"
    ;;
  5|05)
    echo -e "\n${C}--- USER SSH SEDANG AKTIF ---${N}"
    who
    ss -tnp | grep -E ':22|:143'
    ;;
  6|06)
    echo -e "\n${C}--- LIST SSH ---${N}"
    awk -F: '$3 >= 1000 && $1 != "nobody" {print " - " $1}' /etc/passwd
    echo -e "\n${C}--- LIST VLESS ---${N}"
    cat "$DB_VLESS"
    echo -e "\n${C}--- LIST TROJAN ---${N}"
    cat "$DB_TROJAN"
    ;;
  7|07)
    today=$(date +%s)
    awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | while read -r u; do
      exp_sec=$(chage -l "$u" 2>/dev/null | awk -F: '/Account expires/{print $2}' | xargs -I{} date -d "{}" +%s 2>/dev/null)
      if [ -n "$exp_sec" ] && [ "$exp_sec" -lt "$today" ]; then
        userdel -f "$u"
        echo "Hapus SSH expired: $u"
      fi
    done
    echo -e "${G}Pembersihan akun expired selesai.${N}"
    ;;
  8|08)
    ip -s link | awk '/^[0-9]+:/{print $2} /RX:/{getline; print "  Download: " $1/1048576 " MB"} /TX:/{getline; print "  Upload  : " $1/1048576 " MB"}'
    ;;
  9|09)
    ss -tulnp | grep -E ':22|:80|:143|:443|:8080|:53|:5300'
    ;;
  10)
    curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 - --simple
    ;;
  11)
    for s in ssh dropbear dnstt-server xray; do
      systemctl is-active --quiet "$s" && echo -e "$s : ${G}ON${N}" || echo -e "$s : ${R}OFF${N}"
    done
    ;;
  12)
    journalctl -u dnstt-server -n 20 --no-pager
    ;;
  13)
    echo "1. Hapus SSH | 2. Hapus VLESS | 3. Hapus Trojan"
    read -p "Pilih : " h
    read -p "Nama User : " target
    case $h in
      1) userdel -f "$target" 2>/dev/null && echo "SSH $target dihapus." ;;
      2)
        uid=$(grep "^$target |" "$DB_VLESS" | awk -F' \\| ' '{print $2}')
        sed -i "/^$target |/d" "$DB_VLESS"
        [ -n "$uid" ] && jq --arg id "$uid" 'del(.inbounds[0].settings.clients[] | select(.id == $id))' "$XRAY_CFG" > /tmp/xray.tmp && mv /tmp/xray.tmp "$XRAY_CFG" && systemctl restart xray
        echo "VLESS $target dihapus."
        ;;
      3)
        pw=$(grep "^$target |" "$DB_TROJAN" | awk -F' \\| ' '{print $2}')
        sed -i "/^$target |/d" "$DB_TROJAN"
        [ -n "$pw" ] && jq --arg pw "$pw" 'del(.inbounds[1].settings.clients[] | select(.password == $pw))' "$XRAY_CFG" > /tmp/xray.tmp && mv /tmp/xray.tmp "$XRAY_CFG" && systemctl restart xray
        echo "Trojan $target dihapus."
        ;;
    esac
    ;;
  14)
    (crontab -l 2>/dev/null | grep -v '/sbin/reboot'; echo "0 4 * * * /sbin/reboot") | crontab -
    echo -e "${G}Auto reboot diatur setiap jam 04:00 pagi.${N}"
    ;;
  15)
    systemctl restart ssh dropbear dnstt-server xray 2>/dev/null
    echo -e "${G}Semua service direstart.${N}"
    ;;
  16)
    read -p " Domain baru : " nd
    read -p " NS SlowDNS  : " nn
    [ -n "$nd" ] && echo "$nd" > /etc/xray/domain
    if [ -n "$nn" ]; then
      echo "$nn" > /etc/slowdns/ns
      sed -i "s|-privkey-file /etc/slowdns/server.key .* 127.0.0.1:22|-privkey-file /etc/slowdns/server.key $nn 127.0.0.1:22|" /etc/systemd/system/dnstt-server.service
      systemctl daemon-reload && systemctl restart dnstt-server
    fi
    echo -e "${G}Domain & NS diperbarui.${N}"
    ;;
  17)
    echo -e "${Y}Gunakan mode Proxied (Awan Oranye) di Cloudflare untuk SSL otomatis pada $DOM.${N}"
    ;;
  18)
    sync; echo 3 > /proc/sys/vm/drop_caches
    echo -e "${G}Cache RAM dibersihkan.${N}"
    ;;
  *)
    echo -e "${R}Pilihan tidak valid.${N}"
    ;;
esac

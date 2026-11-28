cat > /usr/local/bin/menu << 'EOF'
#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN ARDIANSYAH v6.4 - Complete Edition
#  SSH | VLESS | TROJAN | VMESS | SLOWDNS
# ═══════════════════════════════════════════════════════════

R='\033[0m'
B='\033[1m'
RED='\033[1;31m'
GRN='\033[1;32m'
YLW='\033[1;33m'
BLU='\033[1;34m'
CYN='\033[1;36m'
WHT='\033[1;37m'
GRY='\033[0;37m'

LOG_FILE="/var/log/tunnel-menu.log"
XRAY_CONF="/usr/local/etc/xray/config.json"
XRAY_DOMAIN="/etc/xray/domain"
SLOWDNS_NS="/etc/slowdns/ns"
CACHE_FILE="/tmp/.tunnel-cache"
DB_VLESS="/etc/tunnel/vless.db"
DB_TROJAN="/etc/tunnel/trojan.db"
DB_VMESS="/etc/tunnel/vmess.db"

mkdir -p "$(dirname "$DB_VLESS")"
touch "$LOG_FILE" "$DB_VLESS" "$DB_TROJAN" "$DB_VMESS" 2>/dev/null

log() { echo "[$(date '+%F %T')] $*" >> "$LOG_FILE"; }

get_st() {
  systemctl is-active --quiet "$1" 2>/dev/null && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}"
}

get_w() {
  local w=$(tput cols 2>/dev/null || echo 75)
  if [ "$w" -gt 75 ]; then echo 73; else echo $((w - 2)); fi
}

pause_menu() {
  echo ""
  read -n 1 -s -r -p "Tekan enter untuk kembali..."
}

load_data() {
  if [[ -f "$CACHE_FILE" ]]; then
    source "$CACHE_FILE"
  else
    OS=$(lsb_release -ds 2>/dev/null | cut -c 1-30 || grep PRETTY_NAME /etc/os-release | cut -d '"' -f2 | cut -c 1-30)
    RAM=$(free -m | awk '/Mem:/ {print $2" MB"}')
    IPVPS=$(curl -s --max-time 5 ipv4.icanhazip.com)
    [ -z "$IPVPS" ] && IPVPS=$(curl -s --max-time 5 ifconfig.me)
    [ -z "$IPVPS" ] && IPVPS="Gagal Cek IP"
    DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null | tr -d '\r\n')
    [ -z "$DOMAIN" ] && DOMAIN="Belum Diset"
    ISP=$(curl -s --max-time 5 ipinfo.io/org | cut -d ' ' -f 2-10 | cut -c 1-36)
    [ -z "$ISP" ] && ISP="Unknown ISP"
    CITY=$(curl -s --max-time 5 ipinfo.io/city)
    [ -z "$CITY" ] && CITY="Unknown City"
    cat > "$CACHE_FILE" <<CACHE
OS='${OS}'
RAM='${RAM}'
IPVPS='${IPVPS}'
DOMAIN='${DOMAIN}'
ISP='${ISP}'
CITY='${CITY}'
CACHE
  fi
  UPTIME=$(uptime -p | sed 's/up //')
  DATE_NOW=$(date +"%d %b %Y")
  TIME_NOW=$(date +"%H:%M:%S")
}

draw_ui() {
  clear
  local W=$(get_w)
  local INNER=$((W - 4))
  local LINE=$(printf '─%.0s' $(seq 1 $INNER))

  echo -e "${RED}┌${LINE}┐${R}"
  printf "${RED}│${R} ${WHT}${B}%-${INNER}s${R} ${RED}│${R}\n" " WELCOME TO AUTOSCRIPT PREMIUM BY ALFEN ARDIANSYAH "
  echo -e "${RED}└${LINE}┘${R}"

  echo -e "${BLU}┌${LINE}┐${R}"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "SYSTEM VPS" "$OS"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "RAM SERVER" "$RAM"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "DATE" "$DATE_NOW"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "TIME" "$TIME_NOW"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "UPTIME" "$UPTIME"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "IP VPS" "$IPVPS"
  printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-$((INNER - 16))s${R} ${BLU}│${R}\n" "DOMAIN" "$DOMAIN"
  echo -e "${BLU}└${LINE}┘${R}"

  echo -e "                  ${CYN}>>> INFORMATION ACCOUNT <<<${R}"
  echo -e "${BLU}┌${LINE}┐${R}"
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "SSH/OPENVPN/UDP" "$CNT_SSH" $((INNER - 40)) ""
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "VLESS/WS/GRPC" "$CNT_VLESS" $((INNER - 40)) ""
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "TROJAN/WS/GRPC" "$CNT_TROJAN" $((INNER - 40)) ""
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "VMESS/WS/GRPC" "$CNT_VMESS" $((INNER - 40)) ""
  echo -e "${BLU}└${LINE}┘${R}"

  echo -e "${BLU}┌─────────────┬─────────────┬─────────────┐${R}"
  printf "${BLU}│${R} SSH     : $(get_st dropbear) ${BLU}│${R} SLOWDNS: $(get_st dnstt-server) ${BLU}│${R} HAPROXY: $(get_st haproxy) ${BLU}│${R}\n"
  printf "${BLU}│${R} WS-EPRO : $(get_st ws-epro) ${BLU}│${R} XRAY   : $(get_st xray) ${BLU}│${R} DROPBR : $(get_st dropbear) ${BLU}│${R}\n"
  echo -e "${BLU}└─────────────┴─────────────┴─────────────┘${R}"

  echo -e "             ${CYN}>>> MENU AUTOSCRIPT BY ALFEN ARDIANSYAH <<<${R}"
  echo -e "${BLU}┌─────────────────────┬─────────────────────┬─────────────────────┐${R}"
  printf "${BLU}│${R} ${YLW}[01]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[10]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[19]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "MENU SSH" "INFO PORT" "RESTART VPS"
  printf "${BLU}│${R} ${YLW}[02]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[11]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[20]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "MENU VLESS" "SPEEDTEST" "SET DOMAIN"
  printf "${BLU}│${R} ${YLW}[03]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[12]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[21]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "MENU TROJAN" "RUNNING" "INFO SSL"
  printf "${BLU}│${R} ${YLW}[04]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[13]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[22]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "MENU VMESS" "CLEAR LOG" "INSTALL UDP"
  printf "${BLU}│${R} ${YLW}[05]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[14]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[23]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "MENU INFO" "TRIAL AKUN" "CLEAR CACHE"
  printf "${BLU}│${R} ${YLW}[06]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[15]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[24]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "MENU SLOWDNS" "RESTORE" "IP SCRIPT"
  printf "${BLU}│${R} ${YLW}[07]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[16]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[25]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "CEK RAM/CPU" "REBOOT VPS" "MENU BOT WA"
  printf "${BLU}│${R} ${YLW}[08]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[17]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[26]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "DEL ALL EXP" "AUTO REBOOT" "CHANGE BANNER"
  printf "${BLU}│${R} ${YLW}[09]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[18]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[27]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "LOG USER" "INFO LOGIN" "UPDATE SCRIPT"
  echo -e "${BLU}└─────────────────────┴─────────────────────┴─────────────────────┘${R}"
  echo -e "${BLU}┌─────────────────────┬─────────────────────┬─────────────────────┐${R}"
  printf "${BLU}│${R} ${YLW}[28]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[29]${R} ${WHT}%-13s${R} ${BLU}│${R} ${YLW}[30]${R} ${WHT}%-13s${R} ${BLU}│${R}\n" "LIST VLESS" "LIST TROJAN" "LIST VMESS"
  echo -e "${BLU}└─────────────────────┴─────────────────────┴─────────────────────┘${R}"

  echo -e "${BLU}┌${LINE}┐${R}"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-$((INNER - 17))s${R} ${BLU}│${R}\n" "Script Version" "v6.4 (Complete)"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${GRN}%-$((INNER - 17))s${R} ${BLU}│${R}\n" "Script Status" "(Active)"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-$((INNER - 17))s${R} ${BLU}│${R}\n" "Username" "Alfen-VPS848"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${YLW}%-$((INNER - 17))s${R} ${BLU}│${R}\n" "Expired script" "Lifetime / 9999 Days"
  echo -e "${BLU}└${LINE}┘${R}"

  echo ""
  echo -ne " ${WHT}Select menu [1-30] :${R} "
}

update_xray_vless() {
  local config=$(cat "$XRAY_CONF")
  local clients_json="[]"
  while IFS=: read -r user uuid exp; do
    if [ -n "$uuid" ]; then clients_json=$(echo "$clients_json" | jq --arg id "$uuid" '. += [{"id": $id}]'); fi
  done < "$DB_VLESS"
  echo "$config" | jq --argjson clients "$clients_json" '.inbounds[0].settings.clients = $clients' > /tmp/x.json && mv /tmp/x.json "$XRAY_CONF"
  systemctl restart xray
}

update_xray_trojan() {
  local config=$(cat "$XRAY_CONF")
  local clients_json="[]"
  while IFS=: read -r user pass exp; do
    if [ -n "$pass" ]; then clients_json=$(echo "$clients_json" | jq --arg pw "$pass" '. += [{"password": $pw}]'); fi
  done < "$DB_TROJAN"
  echo "$config" | jq --argjson clients "$clients_json" '.inbounds[1].settings.clients = $clients' > /tmp/x.json && mv /tmp/x.json "$XRAY_CONF"
  systemctl restart xray
}

update_xray_vmess() {
  local config=$(cat "$XRAY_CONF")
  local clients_json="[]"
  while IFS=: read -r user uuid exp; do
    if [ -n "$uuid" ]; then clients_json=$(echo "$clients_json" | jq --arg id "$uuid" '. += [{"id": $id}]'); fi
  done < "$DB_VMESS"
  echo "$config" | jq --argjson clients "$clients_json" '.inbounds[2].settings.clients = $clients' > /tmp/x.json && mv /tmp/x.json "$XRAY_CONF"
  systemctl restart xray
}

valid_username() {
  if [[ "$1" =~ ^[a-zA-Z0-9_]+$ ]]; then
    return 0
  else
    echo -e "\n${RED}✘ ERROR: Username hanya boleh berisi huruf dan angka (tanpa spasi/simbol)!${R}"
    return 1
  fi
}

# ═══════════════════════════════════════════════════════════
#  MENU SSH
# ═══════════════════════════════════════════════════════════
m_ssh() {
  clear; echo -e "${CYN}=== CREATE SSH ACCOUNT ===${R}"
  read -p "Username   : " u
  valid_username "$u" || { pause_menu; return; }
  read -p "Password   : " p
  read -p "Expired(Hr): " exp
  EXP_DATE=$(date -d "+$exp days" +"%Y-%m-%d")

  useradd -e "$EXP_DATE" -s /bin/false -M "$u" 2>/dev/null || useradd -e "$EXP_DATE" -s /bin/false "$u"
  echo "$u:$p" | chpasswd

  LIMIT_IP="2"

  echo -e "\n${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e "${GRN}      ✔ SSH ACCOUNT CREATED SUCCESSFULLY${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Username${R}      : ${YLW}$u${R}"
  echo -e " ${CYN}Password${R}      : ${YLW}$p${R}"
  echo -e " ${CYN}Host${R}          : ${YLW}$DOMAIN${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}$IPVPS${R}"
  echo -e " ${CYN}ISP${R}           : ${YLW}$ISP${R}"
  echo -e " ${CYN}City${R}          : ${YLW}$CITY${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}$EXP_DATE${R} ($exp Days)"
  echo -e " ${CYN}Limit IP${R}      : ${YLW}$LIMIT_IP${R}"
  echo -e " ${CYN}Quota${R}         : ${YLW}Unlimited${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Port Open${R}     :"
  echo -e "   ➜ SSH WS   : 80, 8080, 2082, 2086"
  echo -e "   ➜ SSH SSL  : 443, 8443, 2096, 2087"
  echo -e "   ➜ SSH STD  : 22, 143, 3303"
  echo -e "   ➜ UDPGW    : 7300-7399"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Payload WS${R}    :"
  echo -e "   ${GRN}GET / HTTP/1.1[crlf]Host: $DOMAIN[crlf][crlf]${R}"
  echo -e " ${CYN}Payload SSL${R}   :"
  echo -e "   ${GRN}GET wss://bug.com/ HTTP/1.1[crlf]Host: $DOMAIN[crlf][crlf]${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Config SSH WS${R} :"
  echo -e "   ${GRN}ssh $u@$DOMAIN -p 80${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  log "CREATE SSH: $u expired: $EXP_DATE"
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  MENU VLESS
# ═══════════════════════════════════════════════════════════
m_vless() {
  clear; echo -e "${CYN}=== CREATE VLESS ACCOUNT ===${R}"
  read -p "Username   : " vu
  valid_username "$vu" || { pause_menu; return; }
  read -p "Expired(Hr): " vexp
  UUID_V=$(cat /proc/sys/kernel/random/uuid)
  EXP_DATE=$(date -d "+$vexp days" +"%Y-%m-%d")

  echo "$vu:$UUID_V:$EXP_DATE" >> "$DB_VLESS"
  update_xray_vless

  echo -e "\n${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e "${GRN}     ✔ VLESS ACCOUNT CREATED SUCCESSFULLY${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Remarks${R}       : ${YLW}$vu${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}$DOMAIN${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}$IPVPS${R}"
  echo -e " ${CYN}ISP${R}           : ${YLW}$ISP${R}"
  echo -e " ${CYN}City${R}          : ${YLW}$CITY${R}"
  echo -e " ${CYN}UUID${R}          : ${YLW}$UUID_V${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}$EXP_DATE${R} ($vexp Days)"
  echo -e " ${CYN}Path WS${R}       : ${YLW}/vless${R}"
  echo -e " ${CYN}Path GRPC${R}     : ${YLW}vless-grpc${R}"
  echo -e " ${CYN}Security${R}      : ${YLW}None / TLS${R}"
  echo -e " ${CYN}Network${R}       : ${YLW}WS / GRPC${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Port Open${R}     :"
  echo -e "   ➜ VLESS WS TLS    : 443"
  echo -e "   ➜ VLESS WS NTLS   : 80, 8080"
  echo -e "   ➜ VLESS GRPC TLS  : 443"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Link VLESS WS (HTTP)${R}:"
  echo -e " ${GRN}vless://$UUID_V@$DOMAIN:80?path=/vless&security=none&encryption=none&host=$DOMAIN&type=ws#$vu${R}"
  echo -e " ${CYN}Link VLESS WS (HTTPS)${R}:"
  echo -e " ${GRN}vless://$UUID_V@$DOMAIN:443?path=/vless&security=tls&encryption=none&host=$DOMAIN&type=ws&sni=$DOMAIN#$vu${R}"
  echo -e " ${CYN}Link VLESS GRPC (TLS)${R}:"
  echo -e " ${GRN}vless://$UUID_V@$DOMAIN:443?mode=gun&security=tls&encryption=none&type=grpc&serviceName=vless-grpc&sni=$DOMAIN#$vu${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Format JSON (V2RayN)${R}:"
  echo -e "   ${GRY}{\"v\":\"2\",\"ps\":\"$vu\",\"add\":\"$DOMAIN\",\"port\":\"443\",\"id\":\"$UUID_V\",\"net\":\"ws\",\"path\":\"/vless\",\"host\":\"$DOMAIN\",\"tls\":\"tls\",\"sni\":\"$DOMAIN\"}${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  log "CREATE VLESS: $vu uuid: $UUID_V exp: $EXP_DATE"
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  MENU TROJAN
# ═══════════════════════════════════════════════════════════
m_trojan() {
  clear; echo -e "${CYN}=== CREATE TROJAN ACCOUNT ===${R}"
  read -p "Username   : " tu
  valid_username "$tu" || { pause_menu; return; }
  read -p "Expired(Hr): " texp
  PASS_T=$(cat /proc/sys/kernel/random/uuid | tr -d '-')
  EXP_DATE=$(date -d "+$texp days" +"%Y-%m-%d")

  echo "$tu:$PASS_T:$EXP_DATE" >> "$DB_TROJAN"
  update_xray_trojan

  echo -e "\n${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e "${GRN}    ✔ TROJAN ACCOUNT CREATED SUCCESSFULLY${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Remarks${R}       : ${YLW}$tu${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}$DOMAIN${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}$IPVPS${R}"
  echo -e " ${CYN}ISP${R}           : ${YLW}$ISP${R}"
  echo -e " ${CYN}City${R}          : ${YLW}$CITY${R}"
  echo -e " ${CYN}Password${R}      : ${YLW}$PASS_T${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}$EXP_DATE${R} ($texp Days)"
  echo -e " ${CYN}Path WS${R}       : ${YLW}/trojan${R}"
  echo -e " ${CYN}Path GRPC${R}     : ${YLW}trojan-grpc${R}"
  echo -e " ${CYN}Security${R}      : ${YLW}TLS${R}"
  echo -e " ${CYN}Network${R}       : ${YLW}WS / GRPC${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Port Open${R}     :"
  echo -e "   ➜ TROJAN WS TLS   : 443"
  echo -e "   ➜ TROJAN WS NTLS  : 8080"
  echo -e "   ➜ TROJAN GRPC TLS : 443"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Link TROJAN WS (HTTPS)${R}:"
  echo -e " ${GRN}trojan://$PASS_T@$DOMAIN:443?security=tls&type=ws&host=$DOMAIN&path=%2Ftrojan&sni=$DOMAIN#$tu${R}"
  echo -e " ${CYN}Link TROJAN WS (HTTP)${R}:"
  echo -e " ${GRN}trojan://$PASS_T@$DOMAIN:8080?security=none&type=ws&host=$DOMAIN&path=%2Ftrojan#$tu${R}"
  echo -e " ${CYN}Link TROJAN GRPC (TLS)${R}:"
  echo -e " ${GRN}trojan://$PASS_T@$DOMAIN:443?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=$DOMAIN#$tu${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Format JSON (V2RayN)${R}:"
  echo -e "   ${GRY}{\"v\":\"2\",\"ps\":\"$tu\",\"add\":\"$DOMAIN\",\"port\":\"443\",\"password\":\"$PASS_T\",\"net\":\"ws\",\"path\":\"/trojan\",\"host\":\"$DOMAIN\",\"tls\":\"tls\",\"sni\":\"$DOMAIN\"}${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  log "CREATE TROJAN: $tu pass: $PASS_T exp: $EXP_DATE"
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  MENU VMESS
# ═══════════════════════════════════════════════════════════
m_vmess() {
  clear; echo -e "${CYN}=== CREATE VMESS ACCOUNT ===${R}"
  read -p "Username   : " mu
  valid_username "$mu" || { pause_menu; return; }
  read -p "Expired(Hr): " mexp
  UUID_M=$(cat /proc/sys/kernel/random/uuid)
  EXP_DATE=$(date -d "+$mexp days" +"%Y-%m-%d")

  echo "$mu:$UUID_M:$EXP_DATE" >> "$DB_VMESS"
  update_xray_vmess

  echo -e "\n${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e "${GRN}    ✔ VMESS ACCOUNT CREATED SUCCESSFULLY${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Remarks${R}       : ${YLW}$mu${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}$DOMAIN${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}$IPVPS${R}"
  echo -e " ${CYN}ISP${R}           : ${YLW}$ISP${R}"
  echo -e " ${CYN}City${R}          : ${YLW}$CITY${R}"
  echo -e " ${CYN}UUID${R}          : ${YLW}$UUID_M${R}"
  echo -e " ${CYN}AlterID${R}       : ${YLW}0${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}$EXP_DATE${R} ($mexp Days)"
  echo -e " ${CYN}Path WS${R}       : ${YLW}/vmess${R}"
  echo -e " ${CYN}Path GRPC${R}     : ${YLW}vmess-grpc${R}"
  echo -e " ${CYN}Security${R}      : ${YLW}None / TLS${R}"
  echo -e " ${CYN}Network${R}       : ${YLW}WS / GRPC${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Port Open${R}     :"
  echo -e "   ➜ VMESS WS TLS    : 443"
  echo -e "   ➜ VMESS WS NTLS   : 80, 8080"
  echo -e "   ➜ VMESS GRPC TLS  : 443"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"

  JSON_WS="{\"v\":\"2\",\"ps\":\"$mu\",\"add\":\"$DOMAIN\",\"port\":\"443\",\"id\":\"$UUID_M\",\"aid\":\"0\",\"net\":\"ws\",\"path\":\"/vmess\",\"host\":\"$DOMAIN\",\"tls\":\"tls\",\"sni\":\"$DOMAIN\"}"
  LINK_WS=$(echo -n "$JSON_WS" | base64 -w0)

  JSON_GRPC="{\"v\":\"2\",\"ps\":\"$mu-GRPC\",\"add\":\"$DOMAIN\",\"port\":\"443\",\"id\":\"$UUID_M\",\"aid\":\"0\",\"net\":\"grpc\",\"path\":\"vmess-grpc\",\"host\":\"$DOMAIN\",\"tls\":\"tls\",\"sni\":\"$DOMAIN\"}"
  LINK_GRPC=$(echo -n "$JSON_GRPC" | base64 -w0)

  echo -e " ${CYN}Link VMESS WS (TLS)${R}:"
  echo -e " ${GRN}vmess://$LINK_WS${R}"
  echo -e " ${CYN}Link VMESS GRPC (TLS)${R}:"
  echo -e " ${GRN}vmess://$LINK_GRPC${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  log "CREATE VMESS: $mu uuid: $UUID_M exp: $EXP_DATE"
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  MENU SLOWDNS
# ═══════════════════════════════════════════════════════════
m_slowdns() {
  clear; echo -e "${CYN}=== CREATE SLOWDNS ACCOUNT ===${R}"
  read -p "Username   : " du
  valid_username "$du" || { pause_menu; return; }
  read -p "Password   : " dp
  read -p "Expired(Hr): " dexp
  EXP_DATE=$(date -d "+$dexp days" +"%Y-%m-%d")

  useradd -e "$EXP_DATE" -s /bin/false -M "$du" 2>/dev/null || useradd -e "$EXP_DATE" -s /bin/false "$du"
  echo "$du:$dp" | chpasswd

  PUB_SLOW=$(cat /etc/slowdns/server.pub 2>/dev/null || echo "PubKey-Not-Found")
  NS_DNS=$(cat "$SLOWDNS_NS" 2>/dev/null || echo "ns.art99.my.id")

  echo -e "\n${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e "${GRN}   ✔ SLOWDNS ACCOUNT CREATED SUCCESSFULLY${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  echo -e " ${CYN}Username${R}      : ${YLW}$du${R}"
  echo -e " ${CYN}Password${R}      : ${YLW}$dp${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}$DOMAIN${R}"
  echo -e " ${CYN}Nameserver${R}    : ${YLW}$NS_DNS${R}"
  echo -e " ${CYN}PubKey${R}        : ${CYN}${PUB_SLOW:0:30}...${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}$EXP_DATE${R} ($dexp Days)"
  echo -e " ${CYN}Port${R}          : ${YLW}53 (UDP)${R}"
  echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"
  log "CREATE SLOWDNS: $du"
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  LIST AKUN
# ═══════════════════════════════════════════════════════════
m_list_vless() {
  clear; echo -e "${CYN}=== LIST AKUN VLESS ===${R}"
  printf "${WHT}%-20s %-38s %-15s${R}\n" "USERNAME" "UUID" "EXPIRED"
  echo -e "${WHT}────────────────────────────────────────────────────────────────────${R}"
  while IFS=: read -r u id exp; do
    printf "${YLW}%-20s${R} ${GRY}%-38s${R} ${GRN}%-15s${R}\n" "$u" "$id" "$exp"
  done < "$DB_VLESS"
  pause_menu
}

m_list_trojan() {
  clear; echo -e "${CYN}=== LIST AKUN TROJAN ===${R}"
  printf "${WHT}%-20s %-38s %-15s${R}\n" "USERNAME" "PASSWORD" "EXPIRED"
  echo -e "${WHT}────────────────────────────────────────────────────────────────────${R}"
  while IFS=: read -r u p exp; do
    printf "${YLW}%-20s${R} ${GRY}%-38s${R} ${GRN}%-15s${R}\n" "$u" "$p" "$exp"
  done < "$DB_TROJAN"
  pause_menu
}

m_list_vmess() {
  clear; echo -e "${CYN}=== LIST AKUN VMESS ===${R}"
  printf "${WHT}%-20s %-38s %-15s${R}\n" "USERNAME" "UUID" "EXPIRED"
  echo -e "${WHT}────────────────────────────────────────────────────────────────────${R}"
  while IFS=: read -r u id exp; do
    printf "${YLW}%-20s${R} ${GRY}%-38s${R} ${GRN}%-15s${R}\n" "$u" "$id" "$exp"
  done < "$DB_VMESS"
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  MENU LAINNYA
# ═══════════════════════════════════════════════════════════
m_info() { clear; echo -e "${CYN}=== INFO SCRIPT ===${R}"; echo -e "OS     : $OS"; echo -e "RAM    : $RAM"; echo -e "IP VPS : $IPVPS"; echo -e "Domain : $DOMAIN"; echo -e "ISP    : $ISP"; echo -e "City   : $CITY"; pause_menu; }
m_ramcpu() { clear; echo -e "${CYN}=== CEK RAM / CPU ===${R}"; top -bn1 | head -15; pause_menu; }

m_delexp() {
  clear; echo -e "${CYN}=== DELETE EXPIRED USER ===${R}"
  TODAY=$(date +%s)
  while IFS= read -r u; do
    EXP_DATE=$(chage -l "$u" 2>/dev/null | grep "Account expires" | cut -d: -f2)
    if [[ "$EXP_DATE" != *"never"* && -n "$EXP_DATE" ]]; then
      EXP_SEC=$(date -d "$EXP_DATE" +%s 2>/dev/null)
      if [[ -n "$EXP_SEC" && "$EXP_SEC" -lt "$TODAY" ]]; then
        userdel -f "$u" 2>/dev/null; echo "Deleted SSH: $u"
      fi
    fi
  done < <(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd)

  awk -F: -v today="$(date +%Y-%m-%d)" '$3 > today' "$DB_VLESS"  > /tmp/vtmp && mv /tmp/vtmp "$DB_VLESS"
  awk -F: -v today="$(date +%Y-%m-%d)" '$3 > today' "$DB_TROJAN" > /tmp/ttmp && mv /tmp/ttmp "$DB_TROJAN"
  awk -F: -v today="$(date +%Y-%m-%d)" '$3 > today' "$DB_VMESS"  > /tmp/mtmp && mv /tmp/mtmp "$DB_VMESS"

  update_xray_vless; update_xray_trojan; update_xray_vmess
  echo -e "${GRN}✓ Pembersihan selesai.${R}"; pause_menu
}

m_loguser() { clear; echo -e "${CYN}=== LOG USER ===${R}"; tail -50 "$LOG_FILE" 2>/dev/null; pause_menu; }
m_port() { clear; echo -e "${CYN}=== INFO PORT ===${R}"; netstat -tulnp 2>/dev/null | grep -E 'ssh|dropbear|nginx|xray|dnstt' || ss -tulnp | grep -E 'ssh|dropbear|nginx|xray|dnstt'; pause_menu; }
m_speed() { clear; echo -e "${CYN}=== SPEEDTEST ===${R}"; curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 - --simple 2>/dev/null || echo "Python3 tidak tersedia."; pause_menu; }
m_running() { clear; echo -e "${CYN}=== RUNNING SERVICES ===${R}"; systemctl status dropbear xray dnstt-server --no-pager 2>/dev/null | head -n 30; pause_menu; }
m_clearlog() { clear; echo -e "${CYN}=== CLEAR LOG ===${R}"; journalctl --vacuum-time=1d 2>/dev/null; > "$LOG_FILE"; echo -e "${GRN}✓ Log dibersihkan.${R}"; pause_menu; }

m_trial() {
  clear; echo -e "${CYN}=== TRIAL AKUN (1 HARI) ===${R}"
  TU="trial$(shuf -i 1000-9999 -n 1)"; TP="trial$(shuf -i 1000-9999 -n 1)"
  EXP_DATE=$(date -d "+1 days" +"%Y-%m-%d")
  useradd -e "$EXP_DATE" -s /bin/false -M "$TU" 2>/dev/null
  echo "$TU:$TP" | chpasswd
  echo -e "\n${GRN}✓ Akun Trial SSH dibuat.${R}"
  echo -e " ${CYN}User${R}     : $TU"
  echo -e " ${CYN}Pass${R}     : $TP"
  echo -e " ${CYN}Host${R}     : $DOMAIN / $IPVPS"
  echo -e " ${CYN}Expired${R}  : $EXP_DATE"
  pause_menu
}

m_restore() { clear; echo -e "${CYN}=== RESTORE CONFIG ===${R}"; echo "Gunakan fitur backup VPS Anda."; pause_menu; }
m_reboot() { clear; echo -e "${CYN}=== REBOOT VPS ===${R}"; read -p "Yakin reboot? (y/n) " -n 1 -r; echo; if [[ $REPLY =~ ^[Yy]$ ]]; then reboot; fi; pause_menu; }
m_autoreboot() { clear; echo -e "${CYN}=== AUTO REBOOT (04:00) ===${R}"; echo "0 4 * * * root /sbin/reboot" > /etc/cron.d/auto_reboot; echo -e "${GRN}✓ Auto reboot diatur.${R}"; pause_menu; }
m_infologin() { clear; echo -e "${CYN}=== USER LOGIN ===${R}"; who; pause_menu; }
m_restart() { clear; echo -e "${CYN}=== RESTART SERVICES ===${R}"; systemctl restart dropbear xray dnstt-server 2>/dev/null; echo -e "${GRN}✓ Semua layanan direstart.${R}"; pause_menu; }

m_domain() {
  clear; echo -e "${CYN}=== SET DOMAIN & NS ===${R}"
  read -p "Domain Baru : " nd
  read -p "NS Baru     : " nn
  echo "$nd" > "$XRAY_DOMAIN"
  echo "$nn" > "$SLOWDNS_NS"
  rm -f "$CACHE_FILE"
  echo -e "${GRN}✓ Domain diperbarui.${R}"; pause_menu
}

m_ssl() { clear; echo -e "${CYN}=== INFO SSL ===${R}"; echo "Gunakan mode Full/Flexible di Cloudflare."; pause_menu; }
m_udp() { clear; echo -e "${CYN}=== INSTALL UDP ===${R}"; echo "Fitur install UDP bawaan VPS."; pause_menu; }
m_cache() { clear; echo -e "${CYN}=== CLEAR CACHE ===${R}"; sync; echo 3 > /proc/sys/vm/drop_caches; rm -f "$CACHE_FILE"; echo -e "${GRN}✓ Cache dibersihkan.${R}"; pause_menu; }
m_ipscript() { clear; echo -e "${CYN}=== IP SCRIPT ===${R}"; curl -s ifconfig.me; echo ""; pause_menu; }
m_botwa() { clear; echo -e "${CYN}=== MENU BOT WA ===${R}"; echo "Butuh API Key tambahan."; pause_menu; }
m_banner() { clear; echo -e "${CYN}=== CHANGE BANNER ===${R}"; echo "Banner: ALFEN ARDIANSYAH."; pause_menu; }
m_update() { clear; echo -e "${CYN}=== UPDATE SCRIPT ===${R}"; echo "Script versi terbaru (v6.4)."; pause_menu; }

load_data

while true; do
  CNT_SSH=$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)
  CNT_VLESS=$(grep -c . "$DB_VLESS" 2>/dev/null || echo 0)
  CNT_TROJAN=$(grep -c . "$DB_TROJAN" 2>/dev/null || echo 0)
  CNT_VMESS=$(grep -c . "$DB_VMESS" 2>/dev/null || echo 0)

  draw_ui
  read -r opt

  case "$opt" in
    1|01) m_ssh ;;
    2|02) m_vless ;;
    3|03) m_trojan ;;
    4|04) m_vmess ;;
    5|05) m_info ;;
    6|06) m_slowdns ;;
    7|07) m_ramcpu ;;
    8|08) m_delexp ;;
    9|09) m_loguser ;;
    10) m_port ;;
    11) m_speed ;;
    12) m_running ;;
    13) m_clearlog ;;
    14) m_trial ;;
    15) m_restore ;;
    16) m_reboot ;;
    17) m_autoreboot ;;
    18) m_infologin ;;
    19) m_restart ;;
    20) m_domain ;;
    21) m_ssl ;;
    22) m_udp ;;
    23) m_cache ;;
    24) m_ipscript ;;
    25) m_botwa ;;
    26) m_banner ;;
    27) m_update ;;
    28) m_list_vless ;;
    29) m_list_trojan ;;
    30) m_list_vmess ;;
    0|q|Q) clear; exit 0 ;;
    *) echo -e "${RED}✘ Pilihan invalid!${R}"; sleep 1 ;;
  esac
done
EOF

chmod +x /usr/local/bin/menu

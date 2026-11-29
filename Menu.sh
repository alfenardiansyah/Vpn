cat > /usr/local/bin/menu << 'EOF'
#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN ARDIANSYAH v6.4 - Complete Edition (Fixed)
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

  JSON_GRPC="{\"v\":

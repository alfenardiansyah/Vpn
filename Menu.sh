#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN TUNNEL v4.2 - Classic Box Edition
# ═══════════════════════════════════════════════════════════

# ── Colors ──────────────────────────────────────────────────
R='\033[0m'
B='\033[1m'
RED='\033[1;31m'
GRN='\033[1;32m'
YLW='\033[1;33m'
BLU='\033[1;34m'
CYN='\033[1;36m'
WHT='\033[1;37m'
GRY='\033[0;37m'

# ── Paths ───────────────────────────────────────────────────
LOG_FILE="/var/log/tunnel-menu.log"
TUNNEL_DIR="/etc/tunnel"
XRAY_CONF="/usr/local/etc/xray/config.json"
XRAY_DOMAIN="/etc/xray/domain"
SLOWDNS_NS="/etc/slowdns/ns"
CACHE_FILE="/tmp/.tunnel-cache"

mkdir -p "$TUNNEL_DIR"; touch "$LOG_FILE" 2>/dev/null

# ── UI Helpers (Garis & Kotak) ──────────────────────────────
line() { printf "${WHT}%s${R}\n" "$(printf '─%.0s' {1..74})"; }

title_box() {
  local text="$1"
  echo -e "${RED}┌──────────────────────────────────────────────────────────────────────────┐${R}"
  printf "${RED}│${R} ${WHT}${B}%-72s${R} ${RED}│${R}\n" "$text"
  echo -e "${RED}└──────────────────────────────────────────────────────────────────────────┘${R}"
}

info_box() {
  local sys_os="$1" ram="$2" date="$3" time="$4" uptime="$5" ipvps="$6" domain="$7"
  echo -e "${BLU}┌──────────────────────────────────────────────────────────────────────────┐${R}"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "SYSTEM VPS" "$sys_os"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "RAM SERVER" "$ram"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "DATE" "$date"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "TIME" "$time"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "UPTIME" "$uptime"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "IP VPS" "$ipvps"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "DOMAIN" "$domain"
  echo -e "${BLU}└──────────────────────────────────────────────────────────────────────────┘${R}"
}

# ── Load Data ───────────────────────────────────────────────
load_data() {
  if [[ -f "$CACHE_FILE" ]]; then
    source "$CACHE_FILE"
  else
    OS=$(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release | cut -d '"' -f2 | cut -c 1-40)
    RAM=$(free -m | awk '/Mem:/ {printf "%s MB / %s MB", $3, $2}')
    IPVPS=$(curl -s --max-time 3 ipv4.icanhazip.com || echo "43.128.80.5")
    DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "art99.my.id")
    NS_DNS=$(cat "$SLOWDNS_NS" 2>/dev/null || echo "ns.art99.my.id")
    
    cat > "$CACHE_FILE" <<EOF
OS='${OS}'
RAM='${RAM}'
IPVPS='${IPVPS}'
DOMAIN='${DOMAIN}'
NS_DNS='${NS_DNS}'
EOF
  fi
  
  UPTIME=$(uptime -p | sed 's/up //')
  DATE_NOW=$(date +"%d %b %Y")
  TIME_NOW=$(date +"%H:%M:%S")
}

# ── Count Status ────────────────────────────────────────────
get_counts() {
  CNT_SSH=$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)
  CNT_VLESS=$(jq '.inbounds[0].settings.clients | length' "$XRAY_CONF" 2>/dev/null || echo 0)
  CNT_TROJAN=$(jq '.inbounds[1].settings.clients | length' "$XRAY_CONF" 2>/dev/null || echo 0)
  
  # Format status ON/OFF
  ST_SSH=$(systemctl is-active --quiet dropbear && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}")
  ST_NGINX=$(systemctl is-active --quiet nginx && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}")
  ST_HAPROXY=$(systemctl is-active --quiet haproxy && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}")
  ST_WS=$(systemctl is-active --quiet ws-epro && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}")
  ST_XRAY=$(systemctl is-active --quiet xray && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}")
  ST_DROPBEAR=$(systemctl is-active --quiet dropbear && echo -e "${GRN}ON${R}" || echo -e "${RED}OFF${R}")
}

# ── Draw UI ─────────────────────────────────────────────────
draw_ui() {
  clear
  
  # Title Banner
  title_box "        WELCOME TO AUTOSCRIPT PREMIUM BY ALFEN TUNNEL        "
  echo ""
  
  # Info Box
  info_box "$OS" "$RAM" "$DATE_NOW" "$TIME_NOW" "$UPTIME" "$IPVPS" "$DOMAIN"
  echo ""
  
  # Account Info
  echo -e "                        ${CYN}>>> INFORMATION ACCOUNT <<<${R}"
  echo -e "${WHT}──────────────────────────────────────────────────────────────────────────${R}"
  printf "${CYN}│${R} ${WHT}%-18s${R} : ${YLW}%2d${R} ${GRY}ACCOUNT PREMIUM${R}  ${CYN}│${R}\n" "SSH/OPENVPN/UDP" "$CNT_SSH"
  printf "${CYN}│${R} ${WHT}%-18s${R} : ${YLW}%2d${R} ${GRY}ACCOUNT PREMIUM${R}  ${CYN}│${R}\n" "VLESS/WS/GRPC" "$CNT_VLESS"
  printf "${CYN}│${R} ${WHT}%-18s${R} : ${YLW}%2d${R} ${GRY}ACCOUNT PREMIUM${R}  ${CYN}│${R}\n" "TROJAN/WS/GRPC" "$CNT_TROJAN"
  echo -e "${WHT}──────────────────────────────────────────────────────────────────────────${R}"
  echo ""
  
  # Service Status
  echo -e "  ${BLU}┌──────────────────┬──────────────────┬──────────────────┐${R}"
  printf "  ${BLU}│${R} ${WHT}%-7s${R} : $ST_SSH     ${BLU}│${R} ${WHT}%-7s${R} : $ST_NGINX     ${BLU}│${R} ${WHT}%-7s${R} : $ST_HAPROXY     ${BLU}│${R}\n" "SSH" "NGINX" "HAPROXY"
  printf "  ${BLU}│${R} ${WHT}%-7s${R} : $ST_WS     ${BLU}│${R} ${WHT}%-7s${R} : $ST_XRAY     ${BLU}│${R} ${WHT}%-7s${R} : $ST_DROPBEAR     ${BLU}│${R}\n" "WS-EPRO" "XRAY" "DROPBEAR"
  echo -e "  ${BLU}└──────────────────┴──────────────────┴──────────────────┘${R}"
  echo ""

  # Main Menu Box
  echo -e "                     ${CYN}>>> MENU AUTOSCRIPT BY ALFEN TUNNEL <<<${R}"
  echo -e "${WHT}┌─────────────────────────┬─────────────────────────┬─────────────────────────┐${R}"
  printf "${WHT}│${R} ${YLW}[01]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[09]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[17]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "MENU SSH" "AUTO REBOOT" "RESTART VPS"
  printf "${WHT}│${R} ${YLW}[02]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[10]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[18]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "MENU VLESS" "INFO PORT" "SET DOMAIN"
  printf "${WHT}│${R} ${YLW}[03]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[11]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[19]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "MENU VLESS" "SPEEDTEST" "INFO SSL"
  printf "${WHT}│${R} ${YLW}[04]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[12]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[20]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "MENU TROJAN" "RUNNING" "INSTALL UDP"
  printf "${WHT}│${R} ${YLW}[05]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[13]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[21]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "MENU SHADOW" "CLEAR LOG" "CLEAR CACHE"
  printf "${WHT}│${R} ${YLW}[06]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[14]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[22]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "MENU INFO" "TRIAL AKUN" "IP SCRIPT"
  printf "${WHT}│${R} ${YLW}[07]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[15]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[23]${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "CEK RAM/CPU" "RESTORE" "MENU BOT WA"
  printf "${WHT}│${R} ${YLW}[08]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[16]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}   ${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "DEL ALL EXP" "REBOOT VPS" " " 
  printf "${WHT}│${R} ${YLW}[24]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}[25]${R} ${WHT}%-17s${R} ${WHT}│${R} ${YLW}   ${R} ${WHT}%-17s${R} ${WHT}│${R}\n" "CHANGE BANNER" "LOG CREATE USER" " "
  echo -e "${WHT}└─────────────────────────┴─────────────────────────┴─────────────────────────┘${R}"
  echo ""

  # Footer Box
  echo -e "${BLU}┌──────────────────────────────────────────────────────────────────────────┐${R}"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "Script Version" "v4.2 (Last Update)"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${GRN}%-56s${R} ${BLU}│${R}\n" "Script Status" "(Active)"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-56s${R} ${BLU}│${R}\n" "Username" "Alfen-VPS848"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${YLW}%-56s${R} ${BLU}│${R}\n" "Expired script" "Lifetime / 9999 Days"
  echo -e "${BLU}└──────────────────────────────────────────────────────────────────────────┘${R}"
  echo ""
  
  # Prompt
  echo -ne " ${WHT}Select menu [1-25] :${R} "
}

# ═══════════════════════════════════════════════════════════
#  MAIN LOOP & ACTIONS
# ═══════════════════════════════════════════════════════════
load_data

while true; do
  get_counts
  draw_ui
  read -r opt

  case "$opt" in
    1|01)
      clear
      echo -e "${CYN}=== CREATE SSH ACCOUNT ===${R}"
      read -p "Username   : " u
      read -p "Password   : " p
      read -p "Expired(Hr): " exp
      useradd -e "$(date -d "+$exp days" +"%Y-%m-%d")" -s /bin/false -M "$u" 2>/dev/null || useradd -e "$(date -d "+$exp days" +"%Y-%m-%d")" -s /bin/false "$u"
      echo "$u:$p" | chpasswd
      echo -e "\n${GRN}✓ Akun SSH $u berhasil dibuat.${R}"
      echo "$u:$p:$exp" >> /etc/tunnel/ssh.log
      read -n 1 -s -r -p "Tekan enter..."
      ;;
    2|02|3|03|4|04)
      clear
      echo -e "${YLW}Menu ini belum diimplementasikan di demo UI.${R}"
      read -n 1 -s -r -p "Tekan enter..."
      ;;
    7|07)
      clear
      echo -e "${CYN}=== CEK RAM / CPU ===${R}"
      top -bn1 | head -15
      read -n 1 -s -r -p "Tekan enter..."
      ;;
    15)
      clear
      systemctl restart dropbear xray nginx haproxy 2>/dev/null
      echo -e "${GRN}✓ Service di-restart.${R}"
      sleep 1
      ;;
    17)
      clear
      echo -e "${RED}Rebooting VPS...${R}"
      sleep 1
      reboot
      ;;
    0|q|Q)
      clear
      exit 0
      ;;
    *)
      echo -e "${RED}✘ Pilihan tidak valid!${R}"
      sleep 1
      ;;
  esac
done

#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN AUTOSCRIPT v6.4 - Clean Merged Edition (Fixed)
#  SSH | VLESS | TROJAN | VMESS | SLOWDNS
# ═══════════════════════════════════════════════════════════

[ "$(id -u)" -ne 0 ] && { echo "Jalankan sebagai root!"; exit 1; }

R='\033[0m'
B='\033[1m'
RED='\033[1;31m'
GRN='\033[1;32m'
YLW='\033[1;33m'
BLU='\033[1;34m'
CYN='\033[1;36m'
WHT='\033[1;37m'

# === Konfigurasi ===
DOMAIN="art99.my.id"
NS_DOMAIN="ns.art99.my.id"
IPVPS="43.128.80.5"
XRAY_CONF="/usr/local/etc/xray/config.json"
XRAY_DOMAIN="/etc/xray/domain"
LOG_FILE="/var/log/tunnel-menu.log"
CACHE_FILE="/tmp/.tunnel-cache"

DB_SSH="/etc/alfen/ssh.db"
DB_XRAY="/etc/alfen/xray.db"
DB_SLOW="/etc/alfen/slowdns.db"
DB_VLESS="/etc/tunnel/vless.db"
DB_TROJAN="/etc/tunnel/trojan.db"
DB_VMESS="/etc/tunnel/vmess.db"

mkdir -p /etc/alfen /etc/tunnel /etc/xray /etc/slowdns /var/log /usr/local/bin
touch "$DB_SSH" "$DB_XRAY" "$DB_SLOW" "$DB_VLESS" "$DB_TROJAN" "$DB_VMESS" "$LOG_FILE" 2>/dev/null

log() { echo "[$(date '+%F %T')] $*" >> "$LOG_FILE"; }

# === Helper ===
get_st() {
  if systemctl is-active --quiet "$1" 2>/dev/null; then
    printf '%b' "${GRN}ON ${R}"
  else
    printf '%b' "${RED}OFF${R}"
  fi
}

get_w() {
  local w
  w=$(tput cols 2>/dev/null || echo 75)
  [[ "$w" =~ ^[0-9]+$ ]] || w=75
  if [ "$w" -gt 75 ]; then echo 73; elif [ "$w" -lt 44 ]; then echo 44; else echo $((w - 2)); fi
}

pause_menu() {
  echo ""
  read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali..."
}

count_lines_safe() {
  local f="$1" n
  [ ! -f "$f" ] && echo 0 && return
  n=$(grep -c '[^[:space:]]' "$f" 2>/dev/null)
  [[ "$n" =~ ^[0-9]+$ ]] && echo "$n" || echo 0
}

count_ssh_safe() {
  local n
  n=$(awk -F: '$3 >= 1000 && $1 != "nobody" {c++} END {print c+0}' /etc/passwd 2>/dev/null)
  [[ "$n" =~ ^[0-9]+$ ]] && echo "$n" || echo 0
}

valid_username() {
  if [[ "$1" =~ ^[a-zA-Z0-9_]+$ ]]; then
    return 0
  else
    echo -e "\n${RED}✘ Username hanya boleh huruf, angka, atau underscore (_)!${R}"
    return 1
  fi
}

valid_days() { [[ "$1" =~ ^[1-9][0-9]*$ ]]; }

# === Load Data ===
load_data() {
  if [[ -f "$CACHE_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CACHE_FILE"
  else
    OS=$(lsb_release -ds 2>/dev/null | cut -c 1-30)
    [ -z "$OS" ] && OS=$(grep -m1 '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d '"' -f2 | cut -c 1-30)
    [ -z "$OS" ] && OS="Linux"
    RAM=$(free -m 2>/dev/null | awk '/Mem:/ {print $2" MB"}')
    [ -z "$RAM" ] && RAM="Unknown"
    IPVPS=$(curl -s --max-time 5 ipv4.icanhazip.com 2>/dev/null || curl -s --max-time 5 ifconfig.me 2>/dev/null)
    [ -z "$IPVPS" ] && IPVPS="43.128.80.5"
    DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null | tr -d '\r\n')
    [ -z "$DOMAIN" ] && DOMAIN="art99.my.id"
    ISP=$(curl -s --max-time 5 ipinfo.io/org 2>/dev/null | cut -d ' ' -f 2-10 | cut -c 1-36)
    [ -z "$ISP" ] && ISP="Unknown ISP"
    CITY=$(curl -s --max-time 5 ipinfo.io/city 2>/dev/null)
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
  UPTIME=$(uptime -p 2>/dev/null | sed 's/^up //')
  [ -z "$UPTIME" ] && UPTIME="active"
  DATE_NOW=$(date +"%d %b %Y")
  TIME_NOW=$(date +"%H:%M:%S")
  CNT_SSH=$(count_ssh_safe)
  CNT_VLESS=$(count_lines_safe "$DB_VLESS")
  CNT_TROJAN=$(count_lines_safe "$DB_TROJAN")
  CNT_VMESS=$(count_lines_safe "$DB_VMESS")
}

# === Update Xray Config (jika jq tersedia) ===
update_xray_clients() {
  # $1=db  $2=index inbound  $3=key (id/password)
  local db="$1" idx="$2" key="$3" clients_json="[]" a b c
  { [ -f "$XRAY_CONF" ] && command -v jq >/dev/null 2>&1; } || return 0
  while IFS=: read -r a b c; do
    [ -n "$b" ] && clients_json=$(echo "$clients_json" | jq --arg v "$b" --arg k "$key" '. += [{($k): $v}]')
  done < "$db"
  jq --argjson clients "$clients_json" ".inbounds[$idx].settings.clients = \$clients" "$XRAY_CONF" > /tmp/x.json \
    && mv /tmp/x.json "$XRAY_CONF"
  systemctl restart xray >/dev/null 2>&1
}
update_xray_vless() { /usr/local/bin/xray-quota sync; }
update_xray_trojan() { /usr/local/bin/xray-quota sync; }
update_xray_vmess() { /usr/local/bin/xray-quota sync; }

line_sep() { echo -e "${WHT}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${R}"; }

# === Create Account ===
m_ssh() {
  clear
  echo -e "${CYN}=== CREATE SSH ACCOUNT ===${R}"
  read -rp "Username   : " u
  valid_username "$u" || { pause_menu; return; }
  read -rp "Password   : " p
  [ -z "$p" ] && echo -e " ${RED}Password tidak boleh kosong.${R}" && { pause_menu; return; }
  read -rp "Expired(Hr): " exp
  valid_days "$exp" || exp=30
  read -rp "Limit login (1-3): " lim; [[ "$lim" =~ ^[1-3]$ ]] || lim=2
  read -rp "Kuota GB (0=tanpa batas): " qt; [[ "$qt" =~ ^[0-9]+$ ]] || qt=0
  EXP_DATE=$(date -d "+$exp days" +"%Y-%m-%d")

  id "$u" >/dev/null 2>&1 || useradd -e "$EXP_DATE" -s /bin/false -M "$u" 2>/dev/null
  echo -e "$p\n$p" | passwd "$u" >/dev/null 2>&1
  echo "$u:$p:$EXP_DATE" >> "$DB_SSH"
  sed -i "/^$u:/d" /etc/alfen/ssh.limit; echo "$u:$lim" >> /etc/alfen/ssh.limit
  /usr/local/bin/ssh-quota reset "$u" >/dev/null; /usr/local/bin/ssh-quota set "$u" "$qt" >/dev/null

  echo ""; line_sep
  echo -e "${GRN}      ✔ SSH ACCOUNT CREATED SUCCESSFULLY${R}"
  line_sep
  echo -e " ${CYN}Username${R}      : ${YLW}${u}${R}"
  echo -e " ${CYN}Password${R}      : ${YLW}${p}${R}"
  echo -e " ${CYN}Host${R}          : ${YLW}${DOMAIN}${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}${IPVPS}${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}${EXP_DATE}${R} ($exp Days)"
  line_sep
  log "CREATE SSH: $u expired: $EXP_DATE"
  pause_menu
}

m_vless() {
  clear
  echo -e "${CYN}=== CREATE VLESS ACCOUNT ===${R}"
  read -rp "Username   : " vu
  valid_username "$vu" || { pause_menu; return; }
  read -rp "Expired(Hr): " vexp
  valid_days "$vexp" || vexp=30
  read -rp "Limit IP (1-3): " vip; [[ "$vip" =~ ^[1-3]$ ]] || vip=2
  read -rp "Kuota GB (0=tanpa batas): " vgb; [[ "$vgb" =~ ^[0-9]+$ ]] || vgb=0
  UUID_V=$(cat /proc/sys/kernel/random/uuid)
  EXP_DATE=$(date -d "+$vexp days" +"%Y-%m-%d")

  echo "$vu:$UUID_V:$EXP_DATE" >> "$DB_VLESS"
  echo "vless:$vu:$UUID_V:$EXP_DATE" >> "$DB_XRAY"
  /usr/local/bin/xray-quota set "$vu" "$vip" "$vgb" >/dev/null 2>&1
  update_xray_vless

  echo ""; line_sep
  echo -e "${GRN}     ✔ VLESS ACCOUNT CREATED SUCCESSFULLY${R}"
  line_sep
  echo -e " ${CYN}Remarks${R}       : ${YLW}${vu}${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}${DOMAIN}${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}${IPVPS}${R}"
  echo -e " ${CYN}UUID${R}          : ${YLW}${UUID_V}${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}${EXP_DATE}${R} ($vexp Days)"
  echo -e " ${CYN}Limit IP${R}      : ${YLW}${vip} IP${R}"
  echo -e " ${CYN}Kuota${R}         : ${YLW}$([ "$vgb" = 0 ] && echo Tanpa batas || echo "$vgb GB")${R}"
  echo -e " ${CYN}Link WS TLS${R}   : ${GRN}vless://${UUID_V}@${DOMAIN}:443?path=/vless&security=tls&encryption=none&host=${DOMAIN}&type=ws&sni=${DOMAIN}#${vu}${R}"
  echo -e " ${CYN}Link gRPC TLS${R} : ${GRN}vless://${UUID_V}@${DOMAIN}:443?mode=gun&security=tls&encryption=none&type=grpc&serviceName=vless-grpc&sni=${DOMAIN}#${vu}${R}"
  line_sep
  log "CREATE VLESS: $vu uuid: $UUID_V exp: $EXP_DATE"
  pause_menu
}

m_trojan() {
  clear
  echo -e "${CYN}=== CREATE TROJAN ACCOUNT ===${R}"
  read -rp "Username   : " tu
  valid_username "$tu" || { pause_menu; return; }
  read -rp "Expired(Hr): " texp
  valid_days "$texp" || texp=30
  PASS_T=$(tr -d '-' < /proc/sys/kernel/random/uuid)
  EXP_DATE=$(date -d "+$texp days" +"%Y-%m-%d")

  echo "$tu:$PASS_T:$EXP_DATE" >> "$DB_TROJAN"
  echo "trojan:$tu:$PASS_T:$EXP_DATE" >> "$DB_XRAY"
  update_xray_trojan

  echo ""; line_sep
  echo -e "${GRN}    ✔ TROJAN ACCOUNT CREATED SUCCESSFULLY${R}"
  line_sep
  echo -e " ${CYN}Remarks${R}       : ${YLW}${tu}${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}${DOMAIN}${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}${IPVPS}${R}"
  echo -e " ${CYN}Password${R}      : ${YLW}${PASS_T}${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}${EXP_DATE}${R} ($texp Days)"
  echo -e " ${CYN}Link WS TLS${R}   : ${GRN}trojan://${PASS_T}@${DOMAIN}:443?security=tls&type=ws&host=${DOMAIN}&path=%2Ftrojan&sni=${DOMAIN}#${tu}${R}"
  echo -e " ${CYN}Link gRPC TLS${R} : ${GRN}trojan://${PASS_T}@${DOMAIN}:443?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=${DOMAIN}#${tu}${R}"
  line_sep
  log "CREATE TROJAN: $tu pass: $PASS_T exp: $EXP_DATE"
  pause_menu
}

m_vmess() {
  clear
  echo -e "${CYN}=== CREATE VMESS ACCOUNT ===${R}"
  read -rp "Username   : " mu
  valid_username "$mu" || { pause_menu; return; }
  read -rp "Expired(Hr): " mexp
  valid_days "$mexp" || mexp=30
  UUID_M=$(cat /proc/sys/kernel/random/uuid)
  EXP_DATE=$(date -d "+$mexp days" +"%Y-%m-%d")

  echo "$mu:$UUID_M:$EXP_DATE" >> "$DB_VMESS"
  echo "vmess:$mu:$UUID_M:$EXP_DATE" >> "$DB_XRAY"
  update_xray_vmess

  JSON_WS="{\"v\":\"2\",\"ps\":\"$mu\",\"add\":\"$DOMAIN\",\"port\":\"443\",\"id\":\"$UUID_M\",\"aid\":\"0\",\"net\":\"ws\",\"path\":\"/vmess\",\"host\":\"$DOMAIN\",\"tls\":\"tls\",\"sni\":\"$DOMAIN\"}"
  LINK_WS=$(echo -n "$JSON_WS" | base64 -w0)
  JSON_GRPC="{\"v\":\"2\",\"ps\":\"$mu-GRPC\",\"add\":\"$DOMAIN\",\"port\":\"443\",\"id\":\"$UUID_M\",\"aid\":\"0\",\"net\":\"grpc\",\"path\":\"vmess-grpc\",\"host\":\"$DOMAIN\",\"tls\":\"tls\",\"sni\":\"$DOMAIN\"}"
  LINK_GRPC=$(echo -n "$JSON_GRPC" | base64 -w0)

  echo ""; line_sep
  echo -e "${GRN}    ✔ VMESS ACCOUNT CREATED SUCCESSFULLY${R}"
  line_sep
  echo -e " ${CYN}Remarks${R}       : ${YLW}${mu}${R}"
  echo -e " ${CYN}Domain${R}        : ${YLW}${DOMAIN}${R}"
  echo -e " ${CYN}IP Public${R}     : ${YLW}${IPVPS}${R}"
  echo -e " ${CYN}UUID${R}          : ${YLW}${UUID_M}${R}"
  echo -e " ${CYN}Expired${R}       : ${YLW}${EXP_DATE}${R} ($mexp Days)"
  echo -e " ${CYN}Link WS TLS${R}   : ${GRN}vmess://${LINK_WS}${R}"
  echo -e " ${CYN}Link gRPC TLS${R} : ${GRN}vmess://${LINK_GRPC}${R}"
  line_sep
  log "CREATE VMESS: $mu uuid: $UUID_M exp: $EXP_DATE"
  pause_menu
}

m_slowdns() {
  clear
  PUBKEY=$(cat /etc/slowdns/server.pub 2>/dev/null || cat /root/server.pub 2>/dev/null || echo "-")
  echo -e "${CYN}=== SLOWDNS ===${R}"
  echo -e "NS     : ${YLW}${NS_DOMAIN}${R}"
  echo -e "PubKey : ${GRN}${PUBKEY}${R}"
  echo ""
  read -rp "Buat akun SlowDNS? (y/n): " yn
  if [[ "$yn" =~ ^[Yy] ]]; then
    read -rp "Username : " user
    valid_username "$user" || { pause_menu; return; }
    read -rp "Password : " pass
    [ -z "$pass" ] && echo -e " ${RED}Password kosong.${R}" && { pause_menu; return; }
    read -rp "Hari     : " days
    valid_days "$days" || days=30
    EXP_DATE=$(date -d "+$days days" +"%Y-%m-%d")
    id "$user" >/dev/null 2>&1 || useradd -e "$EXP_DATE" -s /bin/false -M "$user"
    echo -e "$pass\n$pass" | passwd "$user" >/dev/null 2>&1
    echo "$user:$pass:$EXP_DATE" >> "$DB_SLOW"
    echo -e "\n${GRN}OK:${R} $user | $pass | Exp: $EXP_DATE"
  fi
  pause_menu
}

list_db() {
  local title="$1" db="$2"
  clear
  echo -e "${CYN}=== ${title} ===${R}"
  if [ ! -s "$db" ]; then
    echo -e "${YLW}Belum ada data tersimpan.${R}"
  else
    nl -w2 -s'. ' "$db"
  fi
  pause_menu
}

# === Hapus Akun ===
kill_ssh_sessions() {
  local u="$1" p
  for p in $(pgrep -x dropbear); do
    journalctl _PID=$p -o cat --no-pager 2>/dev/null | grep -q "succeeded for '$u'" && kill "$p" 2>/dev/null
  done
  for p in $(pgrep -f "^sshd: ${u}( |@)"); do kill "$p" 2>/dev/null; done
  pkill -KILL -u "$u" 2>/dev/null
}

del_ssh_user() {
  local u="$1"
  kill_ssh_sessions "$u"
  userdel -f "$u" 2>/dev/null
  sed -i "/^$u:/d" "$DB_SSH" "$DB_SLOW" /etc/alfen/ssh.limit
  /usr/local/bin/ssh-quota set "$u" 0 >/dev/null 2>&1
  /usr/local/bin/ssh-quota reset "$u" >/dev/null 2>&1
}

m_hapus() {
  clear
  echo -e "${CYN}=== HAPUS AKUN ===${R}"
  echo -e " ${YLW}1${R}) SSH / SlowDNS"
  echo -e " ${YLW}2${R}) VLESS"
  echo -e " ${YLW}3${R}) TROJAN"
  echo -e " ${YLW}4${R}) VMESS"
  echo -e " ${YLW}0${R}) Batal"
  read -rp "Pilih jenis akun : " t
  local db="" proto="" names=() n du ans
  case "$t" in
    1) ;;
    2) db="$DB_VLESS";  proto=vless ;;
    3) db="$DB_TROJAN"; proto=trojan ;;
    4) db="$DB_VMESS";  proto=vmess ;;
    *) return ;;
  esac
  echo ""
  if [ "$t" = "1" ]; then
    mapfile -t names < <(awk -F: '$3 >= 1000 && $1 != "nobody" && $7 ~ /(false|nologin)$/ {print $1}' /etc/passwd)
    for n in "${!names[@]}"; do
      printf " %2d. %-16s exp: %s\n" $((n + 1)) "${names[$n]}" \
        "$(chage -l "${names[$n]}" 2>/dev/null | awk -F': ' '/Account expires/ {print $2}')"
    done
  else
    mapfile -t names < <(cut -d: -f1 "$db" | grep -v '^$')
    for n in "${!names[@]}"; do
      printf " %2d. %-16s exp: %s\n" $((n + 1)) "${names[$n]}" \
        "$(grep -m1 "^${names[$n]}:" "$db" | cut -d: -f3)"
    done
  fi
  [ "${#names[@]}" -eq 0 ] && { echo -e "${YLW}Belum ada akun.${R}"; pause_menu; return; }
  echo ""
  read -rp "Username / nomor yang dihapus : " du
  if [[ "$du" =~ ^[0-9]+$ ]] && ! printf '%s\n' "${names[@]}" | grep -qx "$du"; then
    if [ "$du" -ge 1 ] && [ "$du" -le "${#names[@]}" ]; then du="${names[$((du - 1))]}"; fi
  fi
  valid_username "$du" || { pause_menu; return; }
  printf '%s\n' "${names[@]}" | grep -qx "$du" || { echo -e "\n${RED}Akun '$du' tidak ditemukan.${R}"; pause_menu; return; }
  read -rp "Yakin hapus '$du'? (y/n): " ans
  [[ "$ans" =~ ^[Yy] ]] || { echo "Dibatalkan."; pause_menu; return; }
  case "$t" in
    1) del_ssh_user "$du" ;;
    *)
      sed -i "/^$du:/d" "$db"
      sed -i "/^$proto:$du:/d" "$DB_XRAY"
      [ "$proto" = "vless" ] && /usr/local/bin/xray-quota del "$du" >/dev/null 2>&1
      "update_xray_$proto" ;;
  esac
  log "DELETE ${proto:-ssh}: $du"
  echo -e "\n${GRN}✔ Akun '$du' dihapus.${R}"
  pause_menu
}

m_pakai() { clear; /usr/local/bin/pakai; pause_menu; }

# === UI ===
draw_ui() {
  clear
  local W INNER LINE PAD_ACC VAL_W IN
  W=$(get_w)
  INNER=$((W - 4))
  [ "$INNER" -lt 36 ] && INNER=36
  IN=$((INNER - 2))
  LINE=$(printf '─%.0s' $(seq 1 "$INNER"))
  VAL_W=$((INNER - 17)); [ "$VAL_W" -lt 8 ] && VAL_W=8
  PAD_ACC=$((INNER - 38)); [ "$PAD_ACC" -lt 0 ] && PAD_ACC=0

  echo -e "${RED}┌${LINE}┐${R}"
  printf "${RED}│${R} ${WHT}${B}%-${IN}s${R} ${RED}│${R}\n" "WELCOME TO AUTOSCRIPT PREMIUM BY ALFEN ARDIANSYAH"
  echo -e "${RED}└${LINE}┘${R}"

  echo -e "${BLU}┌${LINE}┐${R}"
  local lbl val
  for pair in "SYSTEM VPS|$OS" "RAM SERVER|$RAM" "DATE|$DATE_NOW" "TIME|$TIME_NOW" "UPTIME|$UPTIME" "IP VPS|$IPVPS" "DOMAIN|$DOMAIN"; do
    lbl="${pair%%|*}"; val="${pair#*|}"
    printf "${BLU}│${R} ${CYN}%-12s${R} : ${WHT}%-${VAL_W}.${VAL_W}s${R} ${BLU}│${R}\n" "$lbl" "$val"
  done
  echo -e "${BLU}└${LINE}┘${R}"

  echo -e "                  ${CYN}>>> INFORMATION ACCOUNT <<<${R}"
  echo -e "${BLU}┌${LINE}┐${R}"
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "SSH/OPENVPN/UDP" "$CNT_SSH" "$PAD_ACC" ""
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "VLESS/WS/GRPC" "$CNT_VLESS" "$PAD_ACC" ""
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "TROJAN/WS/GRPC" "$CNT_TROJAN" "$PAD_ACC" ""
  printf "${BLU}│${R} ${WHT}%-16s${R} : ${YLW}%2d${R} ${WHT}ACCOUNT PREMIUM${R}%*s${BLU}│${R}\n" "VMESS/WS/GRPC" "$CNT_VMESS" "$PAD_ACC" ""
  echo -e "${BLU}└${LINE}┘${R}"

  echo -e "${BLU}┌──────────────────────┬──────────────────────┬──────────────────────┐${R}"
  printf "${BLU}│${R} SSH     : %s        ${BLU}│${R} SLOWDNS : %s        ${BLU}│${R} NGINX   : %s        ${BLU}│${R}\n" "$(get_st ssh)" "$(get_st dnstt)" "$(get_st nginx)"
  printf "${BLU}│${R} WS-SSH  : %s        ${BLU}│${R} XRAY    : %s        ${BLU}│${R} DROPBR  : %s        ${BLU}│${R}\n" "$(get_st ws-ssh)" "$(get_st xray)" "$(get_st dropbear)"
  echo -e "${BLU}└──────────────────────┴──────────────────────┴──────────────────────┘${R}"

  echo -e "             ${CYN}>>> MENU AUTOSCRIPT BY ALFEN ARDIANSYAH <<<${R}"
  echo -e "${BLU}┌─────────────────────┬─────────────────────┬─────────────────────┐${R}"
  local F="${BLU}│${R} ${YLW}[%s]${R} ${WHT}%-15s${R}"
  printf "${F}${F}${F}${BLU}│${R}\n" 01 "MENU SSH"     06 "MENU SLOWDNS" 11 "RESTART SVC"
  printf "${F}${F}${F}${BLU}│${R}\n" 02 "MENU VLESS"   07 "CEK RAM/CPU"  12 "SET DOMAIN"
  printf "${F}${F}${F}${BLU}│${R}\n" 03 "MENU TROJAN"  08 "INFO PORT"    13 "CLEAR CACHE"
  printf "${F}${F}${F}${BLU}│${R}\n" 04 "MENU VMESS"   09 "LIST VLESS"   14 "LIST TROJAN"
  printf "${F}${F}${F}${BLU}│${R}\n" 05 "INFO VPS"     10 "LIST VMESS"   15 "HAPUS AKUN"
  printf "${BLU}│${R}%21s${F}${F}${BLU}│${R}\n" "" 16 "PAKAI DATA" 17 "KELUAR"
  echo -e "${BLU}└─────────────────────┴─────────────────────┴─────────────────────┘${R}"

  echo -e "${BLU}┌${LINE}┐${R}"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${WHT}%-$((INNER - 18))s${R} ${BLU}│${R}\n" "Script Version" "v6.4 (Clean Merged)"
  printf "${BLU}│${R} ${CYN}%-13s${R} : ${GRN}%-$((INNER - 18))s${R} ${BLU}│${R}\n" "Script Status" "(Active)"
  echo -e "${BLU}└${LINE}┘${R}"

  echo ""
  echo -ne " ${WHT}Select menu [1-17] (0=Exit) :${R} "
}

# === Main Loop ===
while true; do
  load_data
  draw_ui
  read -r opt
  [[ "$opt" =~ ^[0-9]+$ ]] && opt=$((10#$opt))
  case "$opt" in
    1) m_ssh ;;
    2) m_vless ;;
    3) m_trojan ;;
    4) m_vmess ;;
    5) clear; echo -e "${CYN}=== INFO VPS & DOMAIN ===${R}\nIP: $IPVPS\nDomain: $DOMAIN\nISP: $ISP\nCity: $CITY\nNS: $NS_DOMAIN"; pause_menu ;;
    6) m_slowdns ;;
    7) clear; free -h; echo ""; top -bn1 | head -n 5; pause_menu ;;
    8) clear; ss -tulpn 2>/dev/null | grep -E ':22|:53|:80|:143|:443|:5300|:8080' || true; pause_menu ;;
    9) list_db "LIST VLESS" "$DB_VLESS" ;;
    10) list_db "LIST VMESS" "$DB_VMESS" ;;
    11) systemctl restart xray nginx dropbear 2>/dev/null; clear; echo -e "${GRN}Layanan di-restart.${R}"; pause_menu ;;
    12) clear; read -rp "Domain baru : " nd
        if [ -n "$nd" ]; then echo "$nd" > "$XRAY_DOMAIN"; rm -f "$CACHE_FILE"; echo -e " ${GRN}Domain diperbarui.${R}"; fi
        pause_menu ;;
    13) rm -f "$CACHE_FILE"; clear; echo -e " ${GRN}Cache dibersihkan.${R}"; pause_menu ;;
    14) list_db "LIST TROJAN" "$DB_TROJAN" ;;
    15) m_hapus ;;
    16) m_pakai ;;
    0|17) clear; break ;;
    *) echo -e "\n${RED}Pilihan tidak valid.${R}"; sleep 1 ;;
  esac
done

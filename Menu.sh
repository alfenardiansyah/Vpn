#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN TUNNEL v4.1 — Clean Edition
# ═══════════════════════════════════════════════════════════

# ── Colors ──────────────────────────────────────────────────
R='\033[0m'
B='\033[1m'
D='\033[2m'
RED='\033[38;5;203m'
GRN='\033[38;5;114m'
YLW='\033[38;5;221m'
BLU='\033[38;5;111m'
MAG='\033[38;5;176m'
CYN='\033[38;5;116m'
GRY='\033[38;5;245m'
WHT='\033[38;5;255m'

# ── Paths ───────────────────────────────────────────────────
LOG_FILE="/var/log/tunnel-menu.log"
TUNNEL_DIR="/etc/tunnel"
XRAY_CONF="/usr/local/etc/xray/config.json"
XRAY_DOMAIN="/etc/xray/domain"
SLOWDNS_NS="/etc/slowdns/ns"
CACHE_FILE="/tmp/.tunnel-cache"

mkdir -p "$TUNNEL_DIR"; touch "$LOG_FILE" 2>/dev/null

# ── Utils ───────────────────────────────────────────────────
log() { echo "[$(date '+%F %T')] $*" >> "$LOG_FILE"; }

confirm() {
  local a
  read -rp "  ${YLW}?${R} $1 ${D}[y/N]${R}: " a
  [[ "$a" =~ ^[Yy]$ ]]
}

pause() {
  echo ""
  read -rp "  ${D}↵ enter untuk lanjut${R}" _
}

title() {
  clear
  printf "\n  ${B}${CYN}%s${R}\n" "$1"
  printf "  ${D}%s${R}\n\n" "$(printf '─%.0s' {1..48})"
}

spinner() {
  local pid=$1 msg=$2 i=0
  local frames='⣾⣽⣻⢿⡿⣟⣯⣷'
  while kill -0 "$pid" 2>/dev/null; do
    printf "\r  ${CYN}${frames:$((i%8)):1}${R} ${D}%s${R}" "$msg"
    ((i++)); sleep 0.08
  done
  printf "\r\033[K"
}

# ── Cache data statis ───────────────────────────────────────
load_cache() {
  [[ -f "$CACHE_FILE" ]] && source "$CACHE_FILE" && return
  {
    ISP=$(curl -s --max-time 3 ipinfo.io/org   | cut -d' ' -f2-9 | cut -c1-30)
    CTY=$(curl -s --max-time 3 ipinfo.io/city)
    IPV=$(curl -s --max-time 3 ipv4.icanhazip.com || echo "43.128.80.5")
    OS=$(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)
    RAM=$(free -m | awk '/Mem:/{print $2}')
    cat > "$CACHE_FILE" <<EOF
ISP='${ISP:-Unknown}'
CTY='${CTY:-Unknown}'
IPV='${IPV:-Unknown}'
OS='${OS:-Unknown}'
RAM='${RAM:-0}'
EOF
  } &
  spinner $! "Mengambil data server"
}

# ── Service helper ──────────────────────────────────────────
svc() {
  if systemctl is-active --quiet "$1" 2>/dev/null; then
    printf "${GRN}●${R} %s" "$2"
  else
    printf "${RED}○${R} %s" "$2"
  fi
}

# ── Header ──────────────────────────────────────────────────
header() {
  local DOM NS
  DOM=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  NS=$(cat "$SLOWDNS_NS"  2>/dev/null || echo "-")

  clear
  printf "\n"
  printf "  ${B}${WHT}ALFEN TUNNEL${R} ${D}v4.1${R}  ${D}·${R}  ${GRY}%s${R}\n" "$OS"
  printf "  ${D}%s${R}\n" "$(printf '─%.0s' {1..60})"
  printf "  ${GRY}ISP${R}  %-20s  ${GRY}IP${R}  %s\n" "$ISP" "$IPV"
  printf "  ${GRY}City${R} %-20s  ${GRY}RAM${R} %s MB\n" "$CTY" "$RAM"
  printf "  ${GRY}Dom${R}  %-20s  ${GRY}NS${R}   %s\n" "$DOM" "$NS"
  printf "  ${D}%s${R}\n" "$(printf '─%.0s' {1..60})"
  printf "  %s   %s   %s\n" "$(svc dropbear SSH)" "$(svc dnstt-server DNS)" "$(svc xray XRAY)"
  printf "\n"
}

# ── Menu ────────────────────────────────────────────────────
menu() {
  local nssh nvl ntj
  nssh=$(awk -F: '$3>=1000 && $1!="nobody"{c++}END{print c+0}' /etc/passwd)
  nvl=$(jq '.inbounds[0].settings.clients|length' "$XRAY_CONF" 2>/dev/null || echo 0)
  ntj=$(jq '.inbounds[1].settings.clients|length' "$XRAY_CONF" 2>/dev/null || echo 0)

  printf "  ${D}Akun:${R}  SSH ${WHT}%s${R}   VLESS ${WHT}%s${R}   TROJAN ${WHT}%s${R}\n\n" "$nssh" "$nvl" "$ntj"

  printf "  ${BLU}┌─${R} ${B}MAIN MENU${R} ${BLU}${D}──────────────────────────────────${R}${BLU}┐${R}\n"
  printf "  ${BLU}│${R}                                                      ${BLU}│${R}\n"
  printf "  ${BLU}│${R}  ${YLW}1${R} SSH       ${YLW}2${R} SLOWDNS    ${YLW}3${R} VLESS     ${YLW}4${R} TROJAN  ${BLU}│${R}\n"
  printf "  ${BLU}│${R}                                                      ${BLU}│${R}\n"
  printf "  ${BLU}│${R}  ${YLW}5${R} Login     ${YLW}6${R} List       ${YLW}7${R} Del Exp   ${YLW}8${R} Traffic ${BLU}│${R}\n"
  printf "  ${BLU}│${R}  ${YLW}9${R} Ports     ${YLW}10${R} Speedtest ${YLW}11${R} Service  ${YLW}12${R} DNSTT   ${BLU}│${R}\n"
  printf "  ${BLU}│${R}                                                      ${BLU}│${R}\n"
  printf "  ${BLU}│${R}  ${YLW}13${R} Del User ${YLW}14${R} Reboot   ${YLW}15${R} Restart  ${YLW}16${R} Domain  ${BLU}│${R}\n"
  printf "  ${BLU}│${R}  ${YLW}17${R} SSL      ${YLW}18${R} Cache    ${RED}0${R}  Exit              ${BLU}│${R}\n"
  printf "  ${BLU}│${R}                                                      ${BLU}│${R}\n"
  printf "  ${BLU}└──────────────────────────────────────────────────────┘${R}\n"
  printf "\n  ${GRN}➜${R} Pilih: "
}

# ── Actions ─────────────────────────────────────────────────

act_ssh() {
  title "SSH Account"
  read -rp "  Username   : " u
  read -rsp "  Password   : " p; echo
  read -rp "  Expired(hr): " exp

  [[ -z "$u" || -z "$p" || ! "$exp" =~ ^[0-9]+$ ]] && { echo "  ${RED}✘ Input invalid${R}"; pause; return; }
  id "$u" &>/dev/null && { echo "  ${RED}✘ User sudah ada${R}"; pause; return; }

  useradd -e "$(date -d "+$exp days" +%F)" -s /bin/false -M "$u" 2>/dev/null \
    || useradd -e "$(date -d "+$exp days" +%F)" -s /bin/false "$u"
  echo "$u:$p" | chpasswd

  local DOM; DOM=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  local O=$(cat <<EOF
╭─ SSH ACCOUNT ────────────────────
│ Host     : $IPV
│ Domain   : $DOM
│ Username : $u
│ Password : $p
│ Port     : 22, 143
│ Expired  : $exp hari
╰──────────────────────────────────
EOF
)
  echo ""; echo -e "${CYN}$O${R}"
  echo "$O" > "$TUNNEL_DIR/ssh-$u.txt"
  log "NEW SSH: $u exp=$exp"
  pause
}

act_slowdns() {
  title "SlowDNS Account"
  read -rp "  Username   : " u
  read -rsp "  Password   : " p; echo
  read -rp "  Expired(hr): " exp

  [[ -z "$u" || -z "$p" || ! "$exp" =~ ^[0-9]+$ ]] && { echo "  ${RED}✘ Input invalid${R}"; pause; return; }

  useradd -e "$(date -d "+$exp days" +%F)" -s /bin/false -M "$u" 2>/dev/null \
    || useradd -e "$(date -d "+$exp days" +%F)" -s /bin/false "$u"
  echo "$u:$p" | chpasswd

  local DOM NS PUB UUID
  DOM=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  NS=$(cat "$SLOWDNS_NS" 2>/dev/null || echo "-")
  PUB=$(cat /etc/slowdns/server.pub 2>/dev/null || echo "-")
  UUID=$(jq -r '.inbounds[0].settings.clients[0].id // empty' "$XRAY_CONF" 2>/dev/null)
  [[ -z "$UUID" ]] && UUID=$(cat /proc/sys/kernel/random/uuid)

  local O=$(cat <<EOF
╭─ SLOWDNS ACCOUNT ─────────────────
│ Domain   : $DOM
│ NS       : $NS
│ Port     : 53 → 5300
│ Username : $u
│ Password : $p
│ UUID     : $UUID
│ PubKey   : ${PUB:0:40}...
│ Expired  : $exp hari
╰───────────────────────────────────
EOF
)
  echo ""; echo -e "${CYN}$O${R}"
  echo "$O" > "$TUNNEL_DIR/slowdns-$u.txt"
  log "NEW SLOWDNS: $u exp=$exp"
  pause
}

act_vless() {
  title "VLESS WS Account"
  read -rp "  Username   : " u
  read -rp "  Expired(hr): " exp

  [[ -z "$u" || ! "$exp" =~ ^[0-9]+$ ]] && { echo "  ${RED}✘ Input invalid${R}"; pause; return; }

  local UUID DOM
  UUID=$(cat /proc/sys/kernel/random/uuid)
  DOM=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")

  cp "$XRAY_CONF" "${XRAY_CONF}.bak" 2>/dev/null
  if jq --arg id "$UUID" '.inbounds[0].settings.clients += [{"id":$id}]' \
       "$XRAY_CONF" > /tmp/xr.json 2>/dev/null; then
    mv /tmp/xr.json "$XRAY_CONF"
    if ! systemctl restart xray 2>/dev/null; then
      mv "${XRAY_CONF}.bak" "$XRAY_CONF" 2>/dev/null
      systemctl restart xray
      echo "  ${RED}✘ Gagal restart xray (rollback)${R}"; pause; return
    fi
  else
    echo "  ${RED}✘ Config invalid${R}"; pause; return
  fi

  local LINK="vless://${UUID}@${DOM}:80?encryption=none&security=none&type=ws&host=${DOM}&path=%2Fvless#${u}"
  local O=$(cat <<EOF
╭─ VLESS WS ───────────────────────
│ Username : $u
│ Domain   : $DOM
│ Port     : 80
│ UUID     : $UUID
│ Path     : /vless
│ Expired  : $exp hari
│
│ $LINK
╰──────────────────────────────────
EOF
)
  echo ""; echo -e "${CYN}$O${R}"
  echo "$O" > "$TUNNEL_DIR/vless-$u.txt"
  log "NEW VLESS: $u"
  pause
}

act_trojan() {
  title "Trojan WS Account"
  read -rp "  Username   : " u
  read -rp "  Expired(hr): " exp

  [[ -z "$u" || ! "$exp" =~ ^[0-9]+$ ]] && { echo "  ${RED}✘ Input invalid${R}"; pause; return; }

  local PW DOM
  PW=$(cat /proc/sys/kernel/random/uuid)
  DOM=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")

  cp "$XRAY_CONF" "${XRAY_CONF}.bak" 2>/dev/null
  if jq --arg pw "$PW" '.inbounds[1].settings.clients += [{"password":$pw}]' \
       "$XRAY_CONF" > /tmp/xr.json 2>/dev/null; then
    mv /tmp/xr.json "$XRAY_CONF"
    if ! systemctl restart xray 2>/dev/null; then
      mv "${XRAY_CONF}.bak" "$XRAY_CONF" 2>/dev/null
      systemctl restart xray
      echo "  ${RED}✘ Gagal restart xray (rollback)${R}"; pause; return
    fi
  else
    echo "  ${RED}✘ Config invalid${R}"; pause; return
  fi

  local LINK="trojan://${PW}@${DOM}:8080?security=none&type=ws&host=${DOM}&path=%2Ftrojan#${u}"
  local O=$(cat <<EOF
╭─ TROJAN WS ──────────────────────
│ Username : $u
│ Domain   : $DOM
│ Port     : 8080
│ Password : $PW
│ Path     : /trojan
│ Expired  : $exp hari
│
│ $LINK
╰──────────────────────────────────
EOF
)
  echo ""; echo -e "${CYN}$O${R}"
  echo "$O" > "$TUNNEL_DIR/trojan-$u.txt"
  log "NEW TROJAN: $u"
  pause
}

act_login() {
  title "Login Sessions"
  if [[ -z "$(who)" ]]; then echo "  ${D}tidak ada user aktif${R}"; else who; fi
  pause
}

act_list() {
  title "Akun Tersimpan"
  if compgen -G "$TUNNEL_DIR/*.txt" >/dev/null; then
    ls -1 "$TUNNEL_DIR"/*.txt | xargs -n1 basename | nl -w2 -s'. '
  else
    echo "  ${D}belum ada akun${R}"
  fi
  pause
}

act_delexp() {
  title "Hapus Akun Expired"
  local n=0
  while IFS= read -r u; do
    local e; e=$(chage -l "$u" 2>/dev/null | grep -i "account expires" | cut -d: -f2-)
    [[ "$e" == *never* || -z "$e" ]] && continue
    local s; s=$(date -d "$e" +%s 2>/dev/null)
    if [[ -n "$s" && "$s" -lt $(date +%s) ]]; then
      userdel -f "$u" 2>/dev/null
      rm -f "$TUNNEL_DIR"/{ssh,slowdns}-"$u".txt
      echo "  ${RED}✘${R} $u"
      log "DEL EXP: $u"; ((n++))
    fi
  done < <(awk -F: '$3>=1000 && $1!="nobody"{print $1}' /etc/passwd)
  [[ $n -eq 0 ]] && echo "  ${GRN}✓${R} tidak ada akun expired"
  pause
}

act_traffic() {
  title "Traffic Interface"
  printf "  ${GRY}%-12s %-16s %-16s${R}\n" "IFACE" "RX" "TX"
  ip -s link | awk '
    /^[0-9]+:/{i=$2}
    /RX:/{getline; r=$1}
    /TX:/{getline; t=$1; if(i) printf "  %-12s %-16s %-16s\n", i, r, t}
  '
  pause
}

act_ports() {
  title "Listening Ports"
  printf "  ${GRY}%-6s %-24s %s${R}\n" "PROTO" "ADDR" "PROC"
  ss -tulnp 2>/dev/null | tail -n +2 | \
    awk '{p=$1; a=$5; n=$7; sub(/users:\(\("/,"",n); sub(/".*/,"",n); printf "  %-6s %-24s %s\n", p, a, n}'
  pause
}

act_speed() {
  title "Speedtest"
  if command -v speedtest-cli &>/dev/null; then
    speedtest-cli --simple
  elif command -v python3 &>/dev/null; then
    curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 - --simple 2>/dev/null
  else
    echo "  ${RED}✘ python3/speedtest tidak tersedia${R}"
  fi
  pause
}

act_service() {
  title "Service Status"
  for s in dropbear xray dnstt-server; do
    printf "  %-15s %s\n" "$s" "$(svc "$s" "")"
  done
  pause
}

act_dnstt() {
  title "DNSTT Log"
  journalctl -u dnstt-server -n 25 --no-pager 2>/dev/null || echo "  ${D}tidak tersedia${R}"
  pause
}

act_deluser() {
  title "Hapus User"
  read -rp "  Username: " u
  if id "$u" &>/dev/null; then
    if confirm "Hapus user '$u'?"; then
      userdel -f "$u" 2>/dev/null
      rm -f "$TUNNEL_DIR"/{ssh,slowdns}-"$u".txt
      echo "  ${GRN}✓${R} '$u' dihapus"
      log "DEL USER: $u"
    fi
  else
    echo "  ${RED}✘ user tidak ditemukan${R}"
  fi
  pause
}

act_reboot() {
  title "Auto Reboot"
  if confirm "Aktifkan auto-reboot jam 04:00?"; then
    echo "0 4 * * * root /sbin/reboot" > /etc/cron.d/auto_reboot
    echo "  ${GRN}✓${R} auto-reboot aktif"
  else
    rm -f /etc/cron.d/auto_reboot
    echo "  ${YLW}✓${R} auto-reboot dimatikan"
  fi
  pause
}

act_restart() {
  title "Restart Services"
  if confirm "Restart dropbear, xray, dnstt-server?"; then
    { systemctl restart dropbear xray dnstt-server; } &
    spinner $! "Merestart service"
    echo "  ${GRN}✓${R} selesai"
  fi
  pause
}

act_domain() {
  title "Domain & NS"
  local d n
  d=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  n=$(cat "$SLOWDNS_NS" 2>/dev/null || echo "-")
  echo "  ${GRY}Domain saat ini${R} : $d"
  echo "  ${GRY}NS saat ini${R}     : $n"
  echo
  read -rp "  Domain baru : " nd
  read -rp "  NS baru     : " nn
  if [[ -n "$nd" && -n "$nn" ]]; then
    mkdir -p "$(dirname "$XRAY_DOMAIN")" "$(dirname "$SLOWDNS_NS")"
    echo "$nd" > "$XRAY_DOMAIN"
    echo "$nn" > "$SLOWDNS_NS"
    echo "  ${GRN}✓${R} diperbarui"
    log "UPDATE DOMAIN: $nd / $nn"
  fi
  pause
}

act_ssl() {
  title "SSL Info"
  local d; d=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  echo "  Domain aktif : ${WHT}$d${R}"
  echo
  echo "  ${GRY}Rekomendasi Cloudflare:${R}"
  echo "  ${GRN}●${R} SSL mode : Full / Flexible"
  echo "  ${GRN}●${R} Always Use HTTPS : ON"
  echo "  ${GRN}●${R} DNS proxied : ON (orange cloud)"
  pause
}

act_cache() {
  title "Clear Cache"
  if confirm "Bersihkan RAM cache?"; then
    sync; echo 3 > /proc/sys/vm/drop_caches
    rm -f "$CACHE_FILE"
    echo "  ${GRN}✓${R} cache dibersihkan"
    log "CLEAR CACHE"
  fi
  pause
}

# ═══════════════════════════════════════════════════════════
#  MAIN
# ═══════════════════════════════════════════════════════════

load_cache

while true; do
  header
  menu
  read -r o
  case "$o" in
    1)  act_ssh ;;
    2)  act_slowdns ;;
    3)  act_vless ;;
    4)  act_trojan ;;
    5)  act_login ;;
    6)  act_list ;;
    7)  act_delexp ;;
    8)  act_traffic ;;
    9)  act_ports ;;
    10) act_speed ;;
    11) act_service ;;
    12) act_dnstt ;;
    13) act_deluser ;;
    14) act_reboot ;;
    15) act_restart ;;
    16) act_domain ;;
    17) act_ssl ;;
    18) act_cache ;;
    0|q|Q)
      clear
      echo "  ${GRN}✓${R} sampai jumpa"
      exit 0
      ;;
    *) echo "  ${RED}✘ pilihan invalid${R}"; sleep 1 ;;
  esac
done

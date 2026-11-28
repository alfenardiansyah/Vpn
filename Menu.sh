#!/bin/bash
# ═══════════════════════════════════════════════════════════
#  ALFEN TUNNEL v4.0 - Modern Edition
#  SSH • SLOWDNS • VLESS • TROJAN Management Panel
# ═══════════════════════════════════════════════════════════

# ── Konstanta & Warna ───────────────────────────────────────
readonly RED='\033[1;31m'
readonly GREEN='\033[1;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[1;34m'
readonly MAGENTA='\033[1;35m'
readonly CYAN='\033[1;36m'
readonly WHITE='\033[1;37m'
readonly GRAY='\033[0;90m'
readonly RESET='\033[0m'

readonly LOG_FILE="/var/log/tunnel-menu.log"
readonly TUNNEL_DIR="/etc/tunnel"
readonly XRAY_CONF="/usr/local/etc/xray/config.json"
readonly XRAY_DOMAIN="/etc/xray/domain"
readonly SLOWDNS_NS="/etc/slowdns/ns"

# Pastikan direktori & log ada
mkdir -p "$TUNNEL_DIR"
touch "$LOG_FILE" 2>/dev/null

# ── Helper Functions ────────────────────────────────────────
log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG_FILE"; }

spinner() {
  local pid=$1 msg=$2 chars='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
  while kill -0 "$pid" 2>/dev/null; do
    for ((i=0; i<${#chars}; i++)); do
      printf "\r${CYAN}  ${chars:$i:1}${RESET} ${GRAY}%s...${RESET}" "$msg"
      sleep 0.08
    done
  done
  printf "\r\033[K"
}

confirm() {
  local prompt=$1
  read -rp "${YELLOW}  ⚠  ${prompt} [y/N]: ${RESET}" ans
  [[ "$ans" =~ ^[Yy]$ ]]
}

pause_menu() {
  echo ""
  read -n 1 -s -r -p "${GRAY}  Tekan [ENTER] untuk kembali...${RESET}"
}

hr() { printf "${MAGENTA}  %s${RESET}\n" "$(printf '─%.0s' {1..50})"; }

# ── Cache Data Statis (fetch sekali) ────────────────────────
CACHE_FILE="/tmp/tunnel-cache-$(date +%Y%m%d).dat"

load_cache() {
  if [[ -f "$CACHE_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$CACHE_FILE"
  else
    ( curl -s --max-time 3 ipinfo.io/org   > /tmp/_isp ) &
    spinner $! "Fetching ISP"
    ( curl -s --max-time 3 ipinfo.io/city  > /tmp/_city ) &
    spinner $! "Fetching City"
    ( curl -s --max-time 3 ipv4.icanhazip.com > /tmp/_ip || echo "43.128.80.5" > /tmp/_ip ) &
    spinner $! "Fetching IP"

    ISP=$(cut -d ' ' -f 2-10 < /tmp/_isp 2>/dev/null | cut -c 1-36)
    CITY=$(cat /tmp/_city 2>/dev/null)
    IP_VPS=$(cat /tmp/_ip 2>/dev/null)
    OS=$(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release | cut -d '"' -f2)
    RAM=$(free -m | awk '/Mem:/ {print $2}')

    cat > "$CACHE_FILE" <<EOF
ISP='${ISP//\'/\'\\\'\'}'
CITY='${CITY//\'/\'\\\'\'}'
IP_VPS='${IP_VPS//\'/\'\\\'\'}'
OS='${OS//\'/\'\\\'\'}'
RAM='${RAM}'
EOF
    rm -f /tmp/_isp /tmp/_city /tmp/_ip
  fi
}

# ── Service Status ──────────────────────────────────────────
svc_status() {
  if systemctl is-active --quiet "$1" 2>/dev/null; then
    echo -e "${GREEN}● ONLINE ${RESET}"
  else
    echo -e "${RED}○ OFFLINE${RESET}"
  fi
}

# ── Header Panel ────────────────────────────────────────────
draw_header() {
  clear
  local DOMAIN NS_DNS
  DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "art99.my.id")
  NS_DNS=$(cat "$SLOWDNS_NS" 2>/dev/null || echo "ns.art99.my.id")

  # Logo gradient
  echo -e "${MAGENTA}"
  cat <<'EOF'
   █████╗ ██╗     ███████╗███████╗███╗   ██╗
  ██╔══██╗██║     ██╔════╝██╔════╝████╗  ██║
  ███████║██║     █████╗  █████╗  ██╔██╗ ██║
  ██╔══██║██║     ██╔══╝  ██╔══╝  ██║╚██╗██║
  ██║  ██║███████╗██║     ███████╗██║ ╚████║
  ╚═╝  ╚═╝╚══════╝╚═╝     ╚══════╝╚═╝  ╚═══╝
EOF
  echo -e "${RESET}${CYAN}         ⚡ TUNNEL MANAGER v4.0 ⚡${RESET}"
  echo -e "${GRAY}      Automated VPN Script • Modern UI${RESET}"
  echo ""

  # Info Panel
  echo -e "${MAGENTA}  ╭──────────────────────────────────────────────────╮${RESET}"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${WHITE}%-37s${MAGENTA}│${RESET}\n" "ISP"     "$ISP"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${WHITE}%-37s${MAGENTA}│${RESET}\n" "OS"      "$OS"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${WHITE}%-37s${MAGENTA}│${RESET}\n" "RAM"     "${RAM} MB"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${WHITE}%-37s${MAGENTA}│${RESET}\n" "City"    "$CITY"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${YELLOW}%-37s${MAGENTA}│${RESET}\n" "IP VPS"  "$IP_VPS"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${YELLOW}%-37s${MAGENTA}│${RESET}\n" "Domain"  "$DOMAIN"
  printf "${MAGENTA}  │${RESET} ${CYAN}%-8s${RESET} : ${YELLOW}%-37s${MAGENTA}│${RESET}\n" "NS DNS"  "$NS_DNS"
  echo -e "${MAGENTA}  ╰──────────────────────────────────────────────────╯${RESET}"
  echo ""

  # Status Service
  echo -e "  ${GRAY}SSH:${RESET}      $(svc_status dropbear)  ${GRAY}│${RESET}  ${GRAY}SLOWDNS:${RESET} $(svc_status dnstt-server)  ${GRAY}│${RESET}  ${GRAY}XRAY:${RESET} $(svc_status xray)"
  echo ""
}

# ── Statistik Akun ──────────────────────────────────────────
draw_stats() {
  local CNT_SSH CNT_VLESS CNT_TROJAN
  CNT_SSH=$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)
  CNT_VLESS=$(jq '.inbounds[0].settings.clients | length' "$XRAY_CONF" 2>/dev/null || echo 0)
  CNT_TROJAN=$(jq '.inbounds[1].settings.clients | length' "$XRAY_CONF" 2>/dev/null || echo 0)

  echo -e "${CYAN}  ╭───────────────── ACCOUNT STATS ─────────────────╮${RESET}"
  echo -e "${CYAN}  │${RESET}  ${GREEN}SSH${RESET}    : ${WHITE}$(printf '%-4s' $CNT_SSH)${RESET}  │  ${GREEN}VLESS${RESET}  : ${WHITE}$(printf '%-4s' $CNT_VLESS)${RESET}  │  ${GREEN}TROJAN${RESET}: ${WHITE}$(printf '%-4s' $CNT_TROJAN)${RESET}  ${CYAN}│${RESET}"
  echo -e "${CYAN}  ╰─────────────────────────────────────────────────╯${RESET}"
  echo ""
}

# ── Menu Items ──────────────────────────────────────────────
draw_menu() {
  echo -e "${MAGENTA}  ╭────────────────${CYAN}  MAIN MENU  ${MAGENTA}─────────────────╮${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[01]${RESET} SSH MENU     ${YELLOW}[07]${RESET} DEL EXP     ${YELLOW}[13]${RESET} DEL USER   ${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[02]${RESET} SLOWDNS      ${YELLOW}[08]${RESET} BANDWIDTH   ${YELLOW}[14]${RESET} AUTO REB   ${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[03]${RESET} VLESS        ${YELLOW}[09]${RESET} INFO PORT   ${YELLOW}[15]${RESET} RESTART    ${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[04]${RESET} TROJAN       ${YELLOW}[10]${RESET} SPEEDTEST   ${YELLOW}[16]${RESET} DOMAIN     ${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[05]${RESET} CEK LOGIN    ${YELLOW}[11]${RESET} RUNNING     ${YELLOW}[17]${RESET} CERT SSL   ${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[06]${RESET} LIST AKUN    ${YELLOW}[12]${RESET} LOG DNSTT   ${YELLOW}[18]${RESET} CLEAR CACHE${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  │${RESET} ${YELLOW}[00]${RESET} EXIT                                        ${MAGENTA}│${RESET}"
  echo -e "${MAGENTA}  ╰──────────────────────────────────────────────────╯${RESET}"
  echo ""
  printf "  ${GREEN}➜${RESET} ${WHITE}Select menu${RESET} ${GRAY}»${RESET} "
}

# ── Backup Config ───────────────────────────────────────────
backup_xray() {
  cp "$XRAY_CONF" "${XRAY_CONF}.bak.$(date +%s)" 2>/dev/null
}

restore_xray() {
  local last_bak
  last_bak=$(ls -t "${XRAY_CONF}".bak.* 2>/dev/null | head -1)
  [[ -n "$last_bak" ]] && cp "$last_bak" "$XRAY_CONF"
}

# ── Generate Link & Output ──────────────────────────────────
save_output() {
  local file=$1 content=$2
  echo "$content" > "${TUNNEL_DIR}/${file}"
  echo -e "${GREEN}  ✔ Disimpan: ${GRAY}${TUNNEL_DIR}/${file}${RESET}"
}

# ═══════════════════════════════════════════════════════════
#  MENU ACTIONS
# ═══════════════════════════════════════════════════════════

action_ssh() {
  clear; hr
  echo -e "${CYAN}  ⚙  CREATE SSH ACCOUNT${RESET}"
  hr
  read -rp "  Username        : " u
  read -rsp "  Password        : " p; echo ""
  read -rp "  Masa aktif (hari): " exp

  if [[ -z "$u" || -z "$p" || ! "$exp" =~ ^[0-9]+$ ]]; then
    echo -e "${RED}  ✘ Input tidak valid!${RESET}"; pause_menu; return
  fi
  if id "$u" &>/dev/null; then
    echo -e "${RED}  ✘ Username sudah ada!${RESET}"; pause_menu; return
  fi

  useradd -e "$(date -d "+$exp days" +"%Y-%m-%d")" -s /bin/false -M "$u" 2>/dev/null \
    || useradd -e "$(date -d "+$exp days" +"%Y-%m-%d")" -s /bin/false "$u"
  echo "$u:$p" | chpasswd

  local DOMAIN; DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  local OUT="╭──────────────────────────────────────────────────╮
│                ✦ AKUN SSH VIP ✦                  │
├──────────────────────────────────────────────────┤
│ Host/IP  : $IP_VPS
│ Domain   : $DOMAIN
│ Username : $u
│ Password : $p
│ Port     : 22, 143
│ Expired  : $exp hari
╰──────────────────────────────────────────────────╯"

  echo -e "\n${CYAN}${OUT}${RESET}"
  save_output "ssh-${u}.txt" "$OUT"
  log "CREATE SSH: $u (exp: $exp days)"
  pause_menu
}

action_slowdns() {
  clear; hr
  echo -e "${CYAN}  ⚙  CREATE SLOWDNS ACCOUNT${RESET}"
  hr
  read -rp "  Username        : " du
  read -rsp "  Password        : " dp; echo ""
  read -rp "  Masa aktif (hari): " dexp

  if [[ -z "$du" || -z "$dp" || ! "$dexp" =~ ^[0-9]+$ ]]; then
    echo -e "${RED}  ✘ Input tidak valid!${RESET}"; pause_menu; return
  fi

  useradd -e "$(date -d "+$dexp days" +"%Y-%m-%d")" -s /bin/false -M "$du" 2>/dev/null \
    || useradd -e "$(date -d "+$dexp days" +"%Y-%m-%d")" -s /bin/false "$du"
  echo "$du:$dp" | chpasswd

  local PUB_SLOW UUID_DNS DOMAIN NS
  PUB_SLOW=$(cat /etc/slowdns/server.pub 2>/dev/null || echo "-")
  UUID_DNS=$(jq -r '.inbounds[0].settings.clients[0].id // empty' "$XRAY_CONF" 2>/dev/null)
  [[ -z "$UUID_DNS" ]] && UUID_DNS=$(cat /proc/sys/kernel/random/uuid)
  DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  NS=$(cat "$SLOWDNS_NS" 2>/dev/null || echo "-")

  local OUT="╭──────────────────────────────────────────────────╮
│              ✦ AKUN SLOWDNS ✦                    │
├──────────────────────────────────────────────────┤
│ Domain     : $DOMAIN
│ Nameserver : $NS
│ Port UDP   : 53 → 5300
│ Username   : $du
│ Password   : $dp
│ UUID       : $UUID_DNS
│ PubKey     : ${PUB_SLOW:0:40}...
│ Expired    : $dexp hari
╰──────────────────────────────────────────────────╯"

  echo -e "\n${CYAN}${OUT}${RESET}"
  save_output "slowdns-${du}.txt" "$OUT"
  log "CREATE SLOWDNS: $du (exp: $dexp days)"
  pause_menu
}

action_vless() {
  clear; hr
  echo -e "${CYAN}  ⚙  CREATE VLESS WS ACCOUNT${RESET}"
  hr
  read -rp "  Username         : " vu
  read -rp "  Masa aktif (hari): " vexp

  if [[ -z "$vu" || ! "$vexp" =~ ^[0-9]+$ ]]; then
    echo -e "${RED}  ✘ Input tidak valid!${RESET}"; pause_menu; return
  fi

  local UUID_V DOMAIN LINK_V
  UUID_V=$(cat /proc/sys/kernel/random/uuid)
  DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")

  backup_xray
  if jq --arg id "$UUID_V" '.inbounds[0].settings.clients += [{"id": $id}]' \
       "$XRAY_CONF" > /tmp/xray.json 2>/dev/null; then
    mv /tmp/xray.json "$XRAY_CONF"
    if ! systemctl restart xray 2>/dev/null; then
      restore_xray; systemctl restart xray
      echo -e "${RED}  ✘ Gagal restart Xray, config dirollback.${RESET}"; pause_menu; return
    fi
  else
    echo -e "${RED}  ✘ Gagal update config Xray.${RESET}"; pause_menu; return
  fi

  LINK_V="vless://${UUID_V}@${DOMAIN}:80?encryption=none&security=none&type=ws&host=${DOMAIN}&path=%2Fvless#${vu}"

  local OUT="╭──────────────────────────────────────────────────╮
│                ✦ AKUN VLESS WS ✦                 │
├──────────────────────────────────────────────────┤
│ Username   : $vu
│ Domain     : $DOMAIN
│ Port       : 80
│ UUID       : $UUID_V
│ Path       : /vless
│ Expired    : $vexp hari
├──────────────────────────────────────────────────┤
│ LINK:
│ $LINK_V
╰──────────────────────────────────────────────────╯"

  echo -e "\n${CYAN}${OUT}${RESET}"
  save_output "vless-${vu}.txt" "$OUT"
  log "CREATE VLESS: $vu (uuid: $UUID_V)"
  pause_menu
}

action_trojan() {
  clear; hr
  echo -e "${CYAN}  ⚙  CREATE TROJAN WS ACCOUNT${RESET}"
  hr
  read -rp "  Username         : " tu
  read -rp "  Masa aktif (hari): " texp

  if [[ -z "$tu" || ! "$texp" =~ ^[0-9]+$ ]]; then
    echo -e "${RED}  ✘ Input tidak valid!${RESET}"; pause_menu; return
  fi

  local PASS_T DOMAIN LINK_T
  PASS_T=$(cat /proc/sys/kernel/random/uuid)
  DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")

  backup_xray
  if jq --arg pw "$PASS_T" '.inbounds[1].settings.clients += [{"password": $pw}]' \
       "$XRAY_CONF" > /tmp/xray.json 2>/dev/null; then
    mv /tmp/xray.json "$XRAY_CONF"
    if ! systemctl restart xray 2>/dev/null; then
      restore_xray; systemctl restart xray
      echo -e "${RED}  ✘ Gagal restart Xray, config dirollback.${RESET}"; pause_menu; return
    fi
  else
    echo -e "${RED}  ✘ Gagal update config Xray.${RESET}"; pause_menu; return
  fi

  LINK_T="trojan://${PASS_T}@${DOMAIN}:8080?security=none&type=ws&host=${DOMAIN}&path=%2Ftrojan#${tu}"

  local OUT="╭──────────────────────────────────────────────────╮
│               ✦ AKUN TROJAN WS ✦                 │
├──────────────────────────────────────────────────┤
│ Username   : $tu
│ Domain     : $DOMAIN
│ Port       : 8080
│ Password   : $PASS_T
│ Path       : /trojan
│ Expired    : $texp hari
├──────────────────────────────────────────────────┤
│ LINK:
│ $LINK_T
╰──────────────────────────────────────────────────╯"

  echo -e "\n${CYAN}${OUT}${RESET}"
  save_output "trojan-${tu}.txt" "$OUT"
  log "CREATE TROJAN: $tu"
  pause_menu
}

action_check_login() {
  clear; hr
  echo -e "${CYAN}  👥  SSH LOGIN SESSIONS${RESET}"
  hr
  if [[ -z "$(who)" ]]; then
    echo -e "${GRAY}  (Tidak ada user login saat ini)${RESET}"
  else
    who | awk '{printf "  %-15s %-10s %s %s\n", $1, $2, $3, $4}'
  fi
  pause_menu
}

action_list_accounts() {
  clear; hr
  echo -e "${CYAN}  📁  DAFTAR AKUN TERSIMPAN${RESET}"
  hr
  if compgen -G "${TUNNEL_DIR}/*.txt" > /dev/null; then
    local i=1
    for f in "${TUNNEL_DIR}"/*.txt; do
      printf "  ${YELLOW}[%02d]${RESET} %s\n" "$i" "$(basename "$f")"
      ((i++))
    done
  else
    echo -e "${GRAY}  (Belum ada akun tersimpan)${RESET}"
  fi
  pause_menu
}

action_del_expired() {
  clear; hr
  echo -e "${YELLOW}  🧹  CHECKING EXPIRED ACCOUNTS${RESET}"
  hr
  local TODAY; TODAY=$(date +%s)
  local count=0
  while IFS= read -r user; do
    local EXP_DATE EXP_SEC
    EXP_DATE=$(chage -l "$user" 2>/dev/null | grep -i "Account expires" | cut -d: -f2-)
    if [[ "$EXP_DATE" != *"never"* && -n "$EXP_DATE" ]]; then
      EXP_SEC=$(date -d "$EXP_DATE" +%s 2>/dev/null)
      if [[ -n "$EXP_SEC" && "$EXP_SEC" -lt "$TODAY" ]]; then
        userdel -f "$user" 2>/dev/null
        rm -f "${TUNNEL_DIR}/ssh-${user}.txt" "${TUNNEL_DIR}/slowdns-${user}.txt"
        echo -e "  ${RED}✘ Dihapus:${RESET} $user"
        log "DELETE EXPIRED: $user"
        ((count++))
      fi
    fi
  done < <(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd)

  [[ $count -eq 0 ]] && echo -e "  ${GREEN}✔ Tidak ada akun expired.${RESET}"
  pause_menu
}

action_bandwidth() {
  clear; hr
  echo -e "${CYAN}  📊  BANDWIDTH USAGE${RESET}"
  hr
  ip -s link | awk '/^[0-9]+:/{iface=$2} /RX:/{getline; rx=$1} /TX:/{getline; tx=$1; if(iface!="") printf "  %-15s RX: %-15s TX: %s\n", iface, rx, tx}'
  pause_menu
}

action_port_info() {
  clear; hr
  echo -e "${CYAN}  🔌  LISTENING PORTS${RESET}"
  hr
  ss -tulnp 2>/dev/null | tail -n +2 | awk '{printf "  %-8s %-22s %s\n", $1, $5, $7}'
  pause_menu
}

action_speedtest() {
  clear; hr
  echo -e "${CYAN}  ⚡  SPEEDTEST${RESET}"
  hr
  if command -v speedtest-cli &>/dev/null; then
    speedtest-cli --simple
  elif command -v python3 &>/dev/null; then
    curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 - --simple 2>/dev/null
  else
    echo -e "${RED}  ✘ Speedtest tidak tersedia.${RESET}"
  fi
  pause_menu
}

action_running() {
  clear; hr
  echo -e "${CYAN}  🚦  SERVICE STATUS${RESET}"
  hr
  for s in dropbear xray dnstt-server ssh; do
    printf "  %-15s %s\n" "$s" "$(svc_status "$s")"
  done
  pause_menu
}

action_log_dnstt() {
  clear; hr
  echo -e "${CYAN}  📜  DNSTT LOG (last 25)${RESET}"
  hr
  journalctl -u dnstt-server -n 25 --no-pager 2>/dev/null || echo "  (Log tidak tersedia)"
  pause_menu
}

action_delete_user() {
  clear; hr
  echo -e "${YELLOW}  🗑  DELETE USER${RESET}"
  hr
  read -rp "  Username: " du
  if id "$du" &>/dev/null; then
    if confirm "Hapus user '$du' secara permanen?"; then
      userdel -f "$du" 2>/dev/null
      rm -f "${TUNNEL_DIR}/ssh-${du}.txt" "${TUNNEL_DIR}/slowdns-${du}.txt"
      echo -e "  ${GREEN}✔ User '$du' dihapus.${RESET}"
      log "DELETE USER: $du"
    else
      echo -e "  ${GRAY}Dibatalkan.${RESET}"
    fi
  else
    echo -e "  ${RED}✘ User tidak ditemukan.${RESET}"
  fi
  pause_menu
}

action_auto_reboot() {
  clear; hr
  echo -e "${CYAN}  🔄  AUTO REBOOT${RESET}"
  hr
  if confirm "Aktifkan auto-reboot setiap jam 04:00?"; then
    echo "0 4 * * * root /sbin/reboot" > /etc/cron.d/auto_reboot
    echo -e "  ${GREEN}✔ Auto-reboot diaktifkan (04:00).${RESET}"
    log "ENABLE AUTO REBOOT"
  else
    rm -f /etc/cron.d/auto_reboot
    echo -e "  ${YELLOW}✔ Auto-reboot dinonaktifkan.${RESET}"
  fi
  pause_menu
}

action_restart() {
  clear; hr
  echo -e "${YELLOW}  🔁  RESTART SERVICES${RESET}"
  hr
  if confirm "Restart semua service (Dropbear, Xray, DNSTT)?"; then
    ( systemctl restart dropbear xray dnstt-server ) &
    spinner $! "Restarting services"
    echo -e "  ${GREEN}✔ Semua service telah direstart.${RESET}"
    log "RESTART ALL SERVICES"
  else
    echo -e "  ${GRAY}Dibatalkan.${RESET}"
  fi
  pause_menu
}

action_domain_ns() {
  clear; hr
  echo -e "${CYAN}  🌐  UPDATE DOMAIN & NAMESERVER${RESET}"
  hr
  read -rp "  Domain baru     (contoh: art99.my.id)  : " ndom
  read -rp "  Nameserver baru (contoh: ns.art99.my.id): " nns

  if [[ -n "$ndom" && -n "$nns" ]]; then
    mkdir -p "$(dirname "$XRAY_DOMAIN")" "$(dirname "$SLOWDNS_NS")"
    echo "$ndom" > "$XRAY_DOMAIN"
    echo "$nns"  > "$SLOWDNS_NS"
    echo -e "  ${GREEN}✔ Domain & NS berhasil diperbarui.${RESET}"
    log "UPDATE DOMAIN: $ndom / $nns"
  else
    echo -e "  ${RED}✘ Input kosong.${RESET}"
  fi
  pause_menu
}

action_cert_ssl() {
  clear; hr
  echo -e "${CYAN}  🔐  CERTIFICATE INFO${RESET}"
  hr
  local DOMAIN; DOMAIN=$(cat "$XRAY_DOMAIN" 2>/dev/null || echo "-")
  echo -e "  ${WHITE}Domain aktif:${RESET} $DOMAIN"
  echo ""
  echo -e "  ${GRAY}Rekomendasi:${RESET}"
  echo -e "  ${GREEN}✔${RESET} Gunakan Cloudflare SSL mode ${YELLOW}Full${RESET} / ${YELLOW}Flexible${RESET}"
  echo -e "  ${GREEN}✔${RESET} Aktifkan ${YELLOW}Always Use HTTPS${RESET}"
  echo -e "  ${GREEN}✔${RESET} Pastikan DNS proxied (orange cloud)"
  pause_menu
}

action_clear_cache() {
  clear; hr
  echo -e "${CYAN}  🧠  CLEAR RAM CACHE${RESET}"
  hr
  if confirm "Bersihkan cache RAM?"; then
    sync; echo 3 > /proc/sys/vm/drop_caches
    rm -f "$CACHE_FILE"
    echo -e "  ${GREEN}✔ Cache RAM & data statis dibersihkan.${RESET}"
    log "CLEAR CACHE"
  else
    echo -e "  ${GRAY}Dibatalkan.${RESET}"
  fi
  pause_menu
}

# ═══════════════════════════════════════════════════════════
#  MAIN LOOP
# ═══════════════════════════════════════════════════════════

load_cache

while true; do
  draw_header
  draw_stats
  draw_menu
  read -r opt

  case "$opt" in
    1|01) action_ssh ;;
    2|02) action_slowdns ;;
    3|03) action_vless ;;
    4|04) action_trojan ;;
    5|05) action_check_login ;;
    6|06) action_list_accounts ;;
    7|07) action_del_expired ;;
    8|08) action_bandwidth ;;
    9|09) action_port_info ;;
    10)   action_speedtest ;;
    11)   action_running ;;
    12)   action_log_dnstt ;;
    13)   action_delete_user ;;
    14)   action_auto_reboot ;;
    15)   action_restart ;;
    16)   action_domain_ns ;;
    17)   action_cert_ssl ;;
    18)   action_clear_cache ;;
    0|00)
      clear
      echo -e "${CYAN}  👋 Terima kasih! Sampai jumpa.${RESET}"
      exit 0
      ;;
    *)
      echo -e "${RED}  ✘ Pilihan tidak valid!${RESET}"
      sleep 1
      ;;
  esac
done

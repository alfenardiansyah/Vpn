#!/bin/bash

while true; do
  clear
  ISP=$(curl -s ipinfo.io/org | cut -d " " -f 2-10 | cut -c 1-36)
  OS=$(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release | cut -d '"' -f2)
  RAM=$(free -m | awk '/Mem:/ {print $2}')
  CITY=$(curl -s ipinfo.io/city)
  IP_VPS=$(curl -s ipv4.icanhazip.com || echo "43.128.80.5")
  DOMAIN=$(cat /etc/xray/domain 2>/dev/null || echo "art99.my.id")
  NS_DNS=$(cat /etc/slowdns/ns 2>/dev/null || echo "ns.art99.my.id")

  if systemctl is-active --quiet dropbear || systemctl is-active --quiet ssh; then
    ST_SSH="\e[1;32mON \e[0m"
  else
    ST_SSH="\e[1;31mOFF\e[0m"
  fi

  if systemctl is-active --quiet dnstt-server; then
    ST_DNS="\e[1;32mON \e[0m"
  else
    ST_DNS="\e[1;31mOFF\e[0m"
  fi

  if systemctl is-active --quiet xray; then
    ST_XRAY="\e[1;32mON \e[0m"
  else
    ST_XRAY="\e[1;31mOFF\e[0m"
  fi

  CNT_SSH=$(awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | wc -l)
  CNT_VLESS=$(jq '.inbounds[0].settings.clients | length' /usr/local/etc/xray/config.json 2>/dev/null || echo 0)
  CNT_TROJAN=$(jq '.inbounds[1].settings.clients | length' /usr/local/etc/xray/config.json 2>/dev/null || echo 0)

  echo -e "\e[1;35m┌──────────────────────────────────────────────────┐\e[0m"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "ISP" "$ISP"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "OS" "$OS"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "RAM" "${RAM} MB"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "CITY" "$CITY"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "IP VPS" "$IP_VPS"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "DOMAIN" "$DOMAIN"
  printf "\e[1;35m│\e[0m \e[1;32m%-7s\e[0m= \e[1;33m%-39s\e[1;35m│\e[0m\n" "NS DNS" "$NS_DNS"
  echo -e "\e[1;35m├───────────────┬──────────────────┬───────────────┤\e[0m"
  echo -e "\e[1;35m│\e[0m  \e[1;37mSSH : $ST_SSH\e[0m  \e[1;35m│\e[0m  \e[1;37mSLOWDNS : $ST_DNS\e[0m \e[1;35m│\e[0m  \e[1;37mXRAY : $ST_XRAY\e[0m  \e[1;35m│\e[0m"
  echo -e "\e[1;35m├───────────────┴───\e[1;36m[ MAIN MENU ]\e[1;35m──────────────────┤\e[0m"
  echo -e "\e[1;35m│\e[0m \e[1;33m[01]\e[0m \e[1;37mSSH MENU\e[0m      \e[1;33m[07]\e[0m \e[1;37mDEL ALL EXP\e[0m   \e[1;33m[13]\e[0m \e[1;37mDEL AKUN\e[0m    \e[1;35m│\e[0m"
  echo -e "\e[1;35m│\e[0m \e[1;33m[02]\e[0m \e[1;37mSLOWDNS MENU\e[0m  \e[1;33m[08]\e[0m \e[1;37mBANDWIDTH\e[0m     \e[1;33m[14]\e[0m \e[1;37mAUTO REBOOT\e[0m \e[1;35m│\e[0m"
  echo -e "\e[1;35m│\e[0m \e[1;33m[03]\e[0m \e[1;37mVLESS MENU\e[0m    \e[1;33m[09]\e[0m \e[1;37mINFO PORT\e[0m     \e[1;33m[15]\e[0m \e[1;37mRESTART\e[0m     \e[1;35m│\e[0m"
  echo -e "\e[1;35m│\e[0m \e[1;33m[04]\e[0m \e[1;37mTROJAN MENU\e[0m   \e[1;33m[10]\e[0m \e[1;37mSPEEDTEST\e[0m     \e[1;33m[16]\e[0m \e[1;37mDOMAIN & NS\e[0m \e[1;35m│\e[0m"
  echo -e "\e[1;35m│\e[0m \e[1;33m[05]\e[0m \e[1;37mCEK LOGIN\e[0m     \e[1;33m[11]\e[0m \e[1;37mRUNNING\e[0m       \e[1;33m[17]\e[0m \e[1;37mCERT SSL\e[0m    \e[1;35m│\e[0m"
  echo -e "\e[1;35m│\e[0m \e[1;33m[06]\e[0m \e[1;37mLIST AKUN\e[0m     \e[1;33m[12]\e[0m \e[1;37mLOG DNSTT\e[0m     \e[1;33m[18]\e[0m \e[1;37mCLEAR CACHE\e[0m \e[1;35m│\e[0m"
  echo -e "\e[1;35m└──────────────────────────────────────────────────┘\e[0m"
  echo -e "      \e[1;33mSSH = $CNT_SSH     VLESS = $CNT_VLESS     TROJAN = $CNT_TROJAN\e[0m"
  echo -e "\e[1;32m┌──────────────────────────────────────────────────┐\e[0m"
  printf "\e[1;32m│\e[0m \e[1;36m%-14s\e[0m= \e[1;33m%-33s\e[1;32m│\e[0m\n" "Version" "V3.0 - ALFEN TUNNEL"
  printf "\e[1;32m│\e[0m \e[1;36m%-14s\e[0m= \e[1;33m%-33s\e[1;32m│\e[0m\n" "User" "Alfen-VPS848"
  printf "\e[1;32m│\e[0m \e[1;36m%-14s\e[0m= \e[1;32m%-33s\e[1;32m│\e[0m\n" "Script Status" "2026-11-29 (Active)"
  echo -e "\e[1;32m└──────────────────────────────────────────────────┘\e[0m"
  echo ""
  read -p "Select menu : " opt

  case $opt in
    1|01)
      clear
      read -p "Nama / Username SSH : " u
      read -p "Sandi / Password SSH  : " p
      read -p "Masa aktif (hari)     : " exp
      useradd -e "$(date -d "+$exp days" +"%Y-%m-%d")" -s /bin/false -M "$u" 2>/dev/null || useradd -e "$(date -d "+$exp days" +"%Y-%m-%d")" -s /bin/false "$u"
      echo "$u:$p" | chpasswd
      OUT_SSH="┌──────────────────────────────────────────────────┐
│                   AKUN SSH VIP                   │
├──────────────────────────────────────────────────┤
│ Host / IP  : $IP_VPS
│ Domain     : $DOMAIN
│ Nama       : $u
│ Sandi      : $p
│ Port SSH   : 22, 143
│ Expired    : $exp Hari
└──────────────────────────────────────────────────┘"
      echo -e "\e[1;36m$OUT_SSH\e[0m"
      echo "$OUT_SSH" > "/etc/tunnel/ssh-${u}.txt"
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    2|02)
      clear
      read -p "Nama / Username SlowDNS : " dns_user
      read -p "Sandi / Password SlowDNS  : " dns_pass
      read -p "Masa aktif (hari)         : " dns_exp
      useradd -e "$(date -d "+$dns_exp days" +"%Y-%m-%d")" -s /bin/false -M "$dns_user" 2>/dev/null || useradd -e "$(date -d "+$dns_exp days" +"%Y-%m-%d")" -s /bin/false "$dns_user"
      echo "$dns_user:$dns_pass" | chpasswd
      PUB_SLOW=$(cat /etc/slowdns/server.pub 2>/dev/null || echo "41fdd6a103a7e6e55158a718cff062b764e2d0e4c10469bc4f62d50e6f5ecb1c")
      UUID_DNS=$(jq -r '.inbounds[0].settings.clients[0].id // empty' /usr/local/etc/xray/config.json 2>/dev/null)
      [ -z "$UUID_DNS" ] && UUID_DNS=$(cat /proc/sys/kernel/random/uuid)
      OUT_DNS="┌──────────────────────────────────────────────────┐
│                AKUN SLOWDNS (DNSTT)              │
├──────────────────────────────────────────────────┤
│ Domain     : $DOMAIN
│ Nameserver : $NS_DNS
│ Port UDP   : 53 (Redirect 5300)
│ Nama       : $dns_user
│ Sandi      : $dns_pass
│ UUID       : $UUID_DNS
│ PubKey     : $PUB_SLOW
│ Expired    : $dns_exp Hari
└──────────────────────────────────────────────────┘"
      echo -e "\e[1;36m$OUT_DNS\e[0m"
      echo "$OUT_DNS" > "/etc/tunnel/slowdns-${dns_user}.txt"
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    3|03)
      clear
      read -p "Nama / Username VLESS : " vu
      read -p "Masa aktif (hari)       : " vexp
      UUID_V=$(cat /proc/sys/kernel/random/uuid)
      jq --arg id "$UUID_V" '.inbounds[0].settings.clients += [{"id": $id}]' /usr/local/etc/xray/config.json > /tmp/xray.json && mv /tmp/xray.json /usr/local/etc/xray/config.json
      systemctl restart xray
      LINK_V="vless://${UUID_V}@${DOMAIN}:80?encryption=none&security=none&type=ws&host=${DOMAIN}&path=%2Fvless#${vu}"
      OUT_V="┌──────────────────────────────────────────────────┐
│                   AKUN VLESS WS                  │
├──────────────────────────────────────────────────┤
│ Nama       : $vu
│ Domain     : $DOMAIN
│ Port       : 80
│ UUID       : $UUID_V
│ Path       : /vless
│ Expired    : $vexp Hari
├──────────────────────────────────────────────────┤
│ Link       : $LINK_V
└──────────────────────────────────────────────────┘"
      echo -e "\e[1;36m$OUT_V\e[0m"
      echo "$OUT_V" > "/etc/tunnel/vless-${vu}.txt"
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    4|04)
      clear
      read -p "Nama / Username Trojan : " tu
      read -p "Masa aktif (hari)        : " texp
      PASS_T=$(cat /proc/sys/kernel/random/uuid)
      jq --arg pw "$PASS_T" '.inbounds[1].settings.clients += [{"password": $pw}]' /usr/local/etc/xray/config.json > /tmp/xray.json && mv /tmp/xray.json /usr/local/etc/xray/config.json
      systemctl restart xray
      LINK_T="trojan://${PASS_T}@${DOMAIN}:8080?security=none&type=ws&host=${DOMAIN}&path=%2Ftrojan#${tu}"
      OUT_T="┌──────────────────────────────────────────────────┐
│                  AKUN TROJAN WS                  │
├──────────────────────────────────────────────────┤
│ Nama       : $tu
│ Domain     : $DOMAIN
│ Port       : 8080
│ Sandi/Pass : $PASS_T
│ Path       : /trojan
│ Expired    : $texp Hari
├──────────────────────────────────────────────────┤
│ Link       : $LINK_T
└──────────────────────────────────────────────────┘"
      echo -e "\e[1;36m$OUT_T\e[0m"
      echo "$OUT_T" > "/etc/tunnel/trojan-${tu}.txt"
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    5|05)
      clear
      echo -e "\e[1;36m=== CEK LOGIN SSH ===\e[0m"
      who
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    6|06)
      clear
      echo -e "\e[1;36m=== DAFTAR AKUN TERSIMPAN ===\e[0m"
      ls -1 /etc/tunnel/*.txt 2>/dev/null || echo "Belum ada akun tersimpan."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    7|07)
      clear
      echo -e "\e[1;33mMengecek akun kadaluarsa...\e[0m"
      TODAY=$(date +%s)
      awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' /etc/passwd | while read user; do
        EXP_DATE=$(chage -l "$user" 2>/dev/null | grep "Account expires" | cut -d: -f2)
        if [[ "$EXP_DATE" != *"never"* && -n "$EXP_DATE" ]]; then
          EXP_SEC=$(date -d "$EXP_DATE" +%s 2>/dev/null)
          if [[ -n "$EXP_SEC" && "$EXP_SEC" -lt "$TODAY" ]]; then
            userdel -f "$user" 2>/dev/null
            rm -f "/etc/tunnel/ssh-${user}.txt" "/etc/tunnel/slowdns-${user}.txt"
            echo "Dihapus (Expired): $user"
          fi
        fi
      done
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    8|08)
      clear
      ip -s link
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    9|09)
      clear
      ss -tulnp
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    10)
      clear
      curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3 - --simple 2>/dev/null || echo "Python3 tidak tersedia untuk speedtest."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    11)
      clear
      systemctl status dropbear xray dnstt-server --no-pager
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    12)
      clear
      journalctl -u dnstt-server -n 25 --no-pager
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    13)
      clear
      read -p "Masukkan Nama / Username yang akan dihapus : " delu
      userdel -f "$delu" 2>/dev/null && echo "User $delu dihapus." || echo "User tidak ditemukan."
      rm -f "/etc/tunnel/ssh-${delu}.txt" "/etc/tunnel/slowdns-${delu}.txt"
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    14)
      clear
      echo "0 4 * * * root /sbin/reboot" > /etc/cron.d/auto_reboot
      echo "Auto reboot diatur setiap jam 04:00."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    15)
      clear
      systemctl restart dropbear xray dnstt-server
      echo "Semua layanan (Dropbear, Xray, DNSTT) berhasil direstart."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    16)
      clear
      read -p "Domain baru (contoh art99.my.id) : " ndom
      read -p "Nameserver baru (contoh ns.art99.my.id) : " nns
      echo "$ndom" > /etc/xray/domain
      echo "$nns" > /etc/slowdns/ns
      echo "Domain & NS diperbarui."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    17)
      clear
      echo "Gunakan Cloudflare SSL Full/Flexible untuk domain $DOMAIN."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    18)
      clear
      sync; echo 3 > /proc/sys/vm/drop_caches
      echo "Cache RAM berhasil dibersihkan."
      echo ""
      read -n 1 -s -r -p "Tekan tombol apa saja untuk kembali ke menu..."
      ;;
    *)
      echo "Pilihan tidak valid."
      sleep 1
      ;;
  esac
done

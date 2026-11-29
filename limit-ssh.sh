#!/bin/bash

# --- SCRIPT LIMIT IP & KUOTA SSH ---

# 1. Pengaturan Limit IP
MAX_IP=3
BAN_TIME=600 # 10 menit
BAN_LOG="/tmp/banned_ssh.txt"

# Cek user yang sudah selesai masa banned-nya
if [ -f "$BAN_LOG" ]; then
    while IFS=: read -r user unban_time; do
        current_time=$(date +%s)
        if [ "$current_time" -gt "$unban_time" ]; then
            usermod -U "$user" 2>/dev/null
            sed -i "/^$user:/d" "$BAN_LOG"
        fi
    done < "$BAN_LOG"
fi

# Cek user aktif
USERS=$(who | awk '{print $1}' | sort -u)
for user in $USERS; do
    IP_COUNT=$(who | grep "^$user " | awk '{print $5}' | tr -d '()' | sort -u | wc -l)
    
    # Jika lebih dari 3 IP, kunci akun
    if [ "$IP_COUNT" -gt "$MAX_IP" ] && ! grep -q "^$user:" "$BAN_LOG"; then
        usermod -L "$user"
        pkill -KILL -u "$user"
        UNBAN_TIME=$(( $(date +%s) + BAN_TIME ))
        echo "$user:$UNBAN_TIME" >> "$BAN_LOG"
        echo "Akun $user diblokir sementara karena melebihi $MAX_IP IP."
    fi
done

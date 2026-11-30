# VPN AUTOSCRIPT OLEH ALFEN ARDIANSYAH

Script otomatis berbasis Bash untuk **VPS Ubuntu 22.04 / 24.04**.
Termux hanya dipakai sebagai remote untuk masuk ke VPS.

## Fitur

- SSH WebSocket (port 80 dan 443), VLESS, Trojan, VMess (WS TLS)
- Batas login dan kuota GB per akun SSH
- Batas IP dan kuota GB per akun VLESS
- Hapus akun lewat menu (nomor 15)

## Persiapan

1. VPS Ubuntu 22.04 atau 24.04 dengan akses root
2. Domain dengan record **A** yang mengarah ke IP VPS
3. Di firewall panel VPS, buka TCP 80, TCP 443, dan UDP 53

## Instal VPS baru

**1. Masuk ke VPS dari Termux:**

```bash
pkg install openssh -y
ssh root@IP_VPS
```

**2. Setelah prompt berubah jadi `root@...#`, jalankan di VPS:**

```bash
apt update -y && apt install -y wget unzip
wget -O setup.sh https://raw.githubusercontent.com/alfenardiansyah/VPN/main/setup.sh
bash setup.sh
```

Isi domain saat diminta. Setelah selesai, ketik `menu`.

## Update VPS yang sudah jalan

Jangan jalankan `setup.sh` lagi, karena akan menimpa config Xray.

```bash
wget -q -O /tmp/a.zip https://raw.githubusercontent.com/alfenardiansyah/VPN/main/alfen-autoscript.zip
unzip -oq /tmp/a.zip -d /root && cd /root/alfen-autoscript && bash install.sh
```

## Perintah harian

```bash
menu                              # menu utama
ssh-quota                         # pemakaian akun SSH
ssh-quota set USER 100            # kuota SSH (GB, 0 = bebas)
ssh-quota reset USER              # reset pemakaian SSH
xray-quota                        # pemakaian dan IP akun VLESS
xray-quota set USER 2 50          # VLESS: maks 2 IP, kuota 50 GB
xray-quota reset USER             # reset pemakaian VLESS
tail -10 /var/log/tunnel-menu.log # catatan aktivitas
```

## Pengaturan aplikasi injek

```
Host    : domain Anda
Port    : 80 (tanpa TLS) atau 443 (SSL/TLS)
Payload : GET / HTTP/1.1[crlf]Host: domain Anda[crlf]Upgrade: websocket[crlf][crlf]
```

## Catatan

- SlowDNS (dnstt) belum dipasang otomatis oleh `setup.sh`.
- Batas IP dan kuota untuk Trojan dan VMess belum tersedia.
- Isi paket ada di `alfen-autoscript.zip`. Jangan diekstrak di GitHub.

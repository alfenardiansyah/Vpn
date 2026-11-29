# AUTOSCRIPT VPN OLEH ALFEN ARDIANSYAH

Script otomatis berbasis Bash murni untuk Termux dan VPS.

## 🚀 Cara Install (Copy - Paste)

Buka aplikasi Termux, lalu **salin semua perintah di kotak di bawah ini**, tempel (paste) ke Termux, lalu tekan Enter.

```bash
pkg update && pkg upgrade -y
pkg install git -y
git clone https://github.com/alfenardiansyah/Vpn.git
cd Vpn
chmod +x *.sh
bash Setup.sh
bash Menu.sh

# AUTOSCRIPT VPN BY ALFEN ARDIANSYAH

pkg update && pkg upgrade -y
pkg install git -y
git clone https://github.com/alfenardiansyah/Vpn.git
cd Vpn
chmod +x *.sh
bash Setup.sh
bash Menu.sh

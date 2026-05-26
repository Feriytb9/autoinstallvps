#!/bin/bash
clear
echo "================================================="
echo "   INSTALLER WINDOWS BY FERIYTB9 (AUTO-PWD)    "
echo "   DIGITALOCEAN VERSION - ONE CLICK INSTALL     "
echo "================================================="

# Detect RAM
TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
PUBLIC_IP=$(curl -s ifconfig.me 2>/dev/null || curl -s icanhazip.com 2>/dev/null)

echo "RAM: ${TOTAL_RAM}MB"
echo "IP: $PUBLIC_IP"
echo ""

if [ "$TOTAL_RAM" -lt 3800 ]; then
    echo "⚠️  RAM kurang dari 4GB - Pilih versi ringan"
    echo ""
fi

echo "Pilih versi Windows yang ingin diinstall:"
echo ""
echo "1. Windows Server 2025 (Paling Baru)"
echo "2. Windows Server 2022 (Standar)"
echo "3. Windows Server 2019 (Stabil)"
echo "4. Windows Server 2016 (Ringan)"
echo "5. Windows Server 2012 R2 (Paling Ringan)"
echo "6. Windows 11 (Butuh RAM Tinggi)"
echo "7. Windows 10 (Butuh RAM Sedang)"
echo "================================================="
read -p "Ketik nomor pilihan Anda (1-7): " pil

case $pil in
    1) ver="2025"; name="Windows Server 2025" ;;
    2) ver="2022"; name="Windows Server 2022" ;;
    3) ver="2019"; name="Windows Server 2019" ;;
    4) ver="2016"; name="Windows Server 2016" ;;
    5) ver="2012"; name="Windows Server 2012 R2" ;;
    6) ver="11"; name="Windows 11 Pro" ;;
    7) ver="10"; name="Windows 10 Pro" ;;
    *) echo "Pilihan tidak tersedia!"; exit 1 ;;
esac

# Save credentials
mkdir -p /root/windows-info
cat > /root/windows-info/rdp-credentials.txt <<EOF
Windows Installation Info (DigitalOcean)
========================================
Installed: $(date)

OS       : $name
IP       : $PUBLIC_IP
Port     : 3389
Username : Administrator
Password : vansyoyaGanteng1cuy

RDP Connection:
  Windows: Win+R → mstsc → $PUBLIC_IP
  Mac: Microsoft Remote Desktop
  Linux: Remmina

VPN Support: ✅ Full (TAP/TUN drivers included)

Timeline:
  00:00 - Download ISO (10-15 min)
  15:00 - Install Windows (15-20 min)
  35:00 - First boot (5-10 min)
  45:00 - RDP Ready!
EOF

echo ""
echo "================================================="
echo "Siap! Menginstall $name..."
echo "================================================="
echo ""
echo "📋 Informasi RDP:"
echo "   IP       : $PUBLIC_IP"
echo "   Port     : 3389"
echo "   Username : Administrator"
echo "   Password : vansyoyaGanteng1cuy"
echo ""
echo "✅ VPN Support: Full (Install VPN manual setelah RDP ready)"
echo ""
echo "💾 Credentials disimpan di:"
echo "   /root/windows-info/rdp-credentials.txt"
echo ""
echo "⏳ Timeline:"
echo "   00:00 - Download ISO (10-15 menit)"
echo "   15:00 - Install Windows (15-20 menit)"
echo "   35:00 - First boot (5-10 menit)"
echo "   45:00 - RDP Ready! ✅"
echo ""
echo "Mohon tunggu, proses download dimulai..."
echo ""
sleep 3

bash <(wget --no-check-certificate -qO- 'https://raw.githubusercontent.com/leitbogioro/Tools/master/Linux_reinstall/InstallNET.sh') -windows $ver -pwd 'vansyoyaGanteng1cuy'

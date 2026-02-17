#!/bin/bash
clear
echo "================================================="
echo "   INSTALLER WINDOWS BY FERIYTB9 (AUTO-PWD)    "
echo "================================================="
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
    1) ver="2025" ;;
    2) ver="2022" ;;
    3) ver="2019" ;;
    4) ver="2016" ;;
    5) ver="2012" ;;
    6) ver="11" ;;
    7) ver="10" ;;
    *) echo "Pilihan tidak tersedia!"; exit 1 ;;
esac

echo ""
echo "Siap! Menginstall Windows $ver..."
echo "Password otomatis: vansyoyaGanteng1cuy"
echo "Mohon tunggu, proses download dimulai..."

bash <(wget --no-check-certificate -qO- 'https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/installNET.sh') -windows $ver -pwd 'vansyoyaGanteng1cuy'

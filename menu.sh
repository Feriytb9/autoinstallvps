#!/bin/bash
#=================================================================
#  INSTALLER WINDOWS BY FERIYTB9  (AUTO-PWD)
#  UPCLOUD VERSION - ONE CLICK INSTALL  |  v2 (ringan & stabil)
#=================================================================
set -o pipefail

# ---- warna ----
green='\033[32m'; yellow='\033[33m'; red='\033[31m'; cyan='\033[36m'; plain='\033[0m'

# ---- password tetap ----
WINPASS='vansyoyaGanteng1cuy'
ENGINE='https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/installNET.sh'

clear
echo "================================================="
echo "   INSTALLER WINDOWS BY FERIYTB9 (AUTO-PWD)      "
echo "   UPCLOUD VERSION - ONE CLICK  |  v2 ringan     "
echo "================================================="

# ---- harus root ----
if [ "$(id -u)" -ne 0 ]; then
    echo -e "${red}Harus jalan sebagai root. Coba: sudo su${plain}"
    exit 1
fi

# ---- deteksi RAM ----
TOTAL_RAM=$(free -m | awk '/^Mem:/{print $2}')
[ -z "$TOTAL_RAM" ] && TOTAL_RAM=0

# ---- deteksi IP (anti-hang, timeout + fallback) ----
get_ip() {
    local ip=""
    for url in "https://ifconfig.me" "https://icanhazip.com" "https://api.ipify.org" "https://ipinfo.io/ip"; do
        ip=$(curl -s --max-time 5 "$url" 2>/dev/null | tr -d '[:space:]')
        if echo "$ip" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$'; then
            echo "$ip"; return 0
        fi
    done
    echo "CEK-MANUAL"
}
PUBLIC_IP=$(get_ip)

echo ""
echo -e "RAM : ${cyan}${TOTAL_RAM}MB${plain}"
echo -e "IP  : ${cyan}${PUBLIC_IP}${plain}"
echo ""

if [ "$TOTAL_RAM" -lt 3800 ]; then
    echo -e "${yellow}RAM di bawah 4GB - disarankan versi RINGAN (opsi 3/4/5).${plain}"
    echo -e "${yellow}Windows 11 / Server 2025 / 2022 bisa gagal boot di RAM kecil.${plain}"
    echo ""
fi

echo "Pilih versi Windows yang ingin diinstall:"
echo ""
echo -e "  1. Windows Server 2025          ${yellow}(butuh RAM >= 4GB)${plain}"
echo -e "  2. Windows Server 2022          ${yellow}(butuh RAM >= 4GB)${plain}"
echo -e "  3. Windows Server 2019          ${green}(stabil, rekomendasi)${plain}"
echo -e "  4. Windows Server 2016          ${green}(ringan)${plain}"
echo -e "  5. Windows Server 2012 R2       ${green}(paling ringan)${plain}"
echo -e "  6. Windows 11 Pro               ${red}(butuh RAM tinggi >= 4GB)${plain}"
echo -e "  7. Windows 10 Pro               ${yellow}(RAM sedang)${plain}"
echo "================================================="
read -rp "Ketik nomor pilihan (1-7): " pil

case "$pil" in
    1) ver="2025";  name="Windows Server 2025";    heavy=1 ;;
    2) ver="2022";  name="Windows Server 2022";    heavy=1 ;;
    3) ver="2019";  name="Windows Server 2019";    heavy=0 ;;
    4) ver="2016";  name="Windows Server 2016";    heavy=0 ;;
    5) ver="2012";  name="Windows Server 2012 R2"; heavy=0 ;;
    6) ver="11";    name="Windows 11 Pro";         heavy=1 ;;
    7) ver="10";    name="Windows 10 Pro";         heavy=1 ;;
    *) echo -e "${red}Pilihan tidak tersedia!${plain}"; exit 1 ;;
esac

# ---- guard RAM untuk versi berat ----
if [ "$heavy" -eq 1 ] && [ "$TOTAL_RAM" -lt 3800 ]; then
    echo ""
    echo -e "${red}PERINGATAN: $name butuh RAM >= 4GB, VPS ini cuma ${TOTAL_RAM}MB.${plain}"
    echo -e "${yellow}Risiko: install stuck / gagal boot / RDP tidak nyala.${plain}"
    read -rp "Tetap lanjut? (ketik 'ya' untuk lanjut): " konfirm
    [ "$konfirm" != "ya" ] && { echo "Dibatalkan. Pilih versi ringan (3/4/5)."; exit 0; }
fi

# ---- catatan: mode Windows (dd) pakai pagefile sendiri, tidak butuh swap partition Linux ----

# ---- simpan kredensial ----
mkdir -p /root/windows-info
cat > /root/windows-info/rdp-credentials.txt <<EOF
Windows Installation Info
=========================
Installed : $(date)

OS        : $name
IP        : $PUBLIC_IP
Port      : 3389
Username  : Administrator
Password  : $WINPASS

RDP Connection:
  Windows : Win+R -> mstsc -> $PUBLIC_IP
  Mac     : Microsoft Remote Desktop
  Linux   : Remmina

Timeline:
  00:00 - Download ISO (10-15 menit)
  15:00 - Install Windows (15-20 menit)
  35:00 - First boot (5-10 menit)
  45:00 - RDP Ready!
EOF

echo ""
echo "================================================="
echo -e "Siap! Menginstall ${green}$name${plain}..."
echo "================================================="
echo ""
echo "Informasi RDP:"
echo "   IP       : $PUBLIC_IP"
echo "   Port     : 3389"
echo "   Username : Administrator"
echo "   Password : $WINPASS"
echo ""
echo "Credentials disimpan di: /root/windows-info/rdp-credentials.txt"
echo ""
echo "Timeline: ISO(10-15m) -> Install(15-20m) -> Boot(5-10m) -> RDP Ready (~45m)"
echo ""
echo "Mohon tunggu, proses download dimulai..."
echo ""
sleep 3

# ---- jalankan engine dengan SetupComplete.bat custom (auto-set password Windows) ----
# Engine Leitbogioro download SetupComplete.bat dari repo dia (password default Teddysun.com).
# Kita patch URL-nya ke versi kita yang isinya: net user Administrator vansyoyaGanteng1cuy.
SETUPBAT_URL='https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/SetupComplete.bat'
# windowsInit.sh custom: chntpw clear SAM + AutoAdminLogon (login pertama zero-touch, no Teddysun.com)
WINIT_URL='https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/windowsInit.sh'

TMP_ENGINE="$(mktemp /tmp/installNET.XXXXXX.sh)"
echo "Mengunduh engine installer..."
if ! wget --no-check-certificate -qO- "$ENGINE" > "$TMP_ENGINE"; then
    echo -e "${red}Gagal download engine installer. Cek koneksi.${plain}"
    exit 1
fi
[ ! -s "$TMP_ENGINE" ] && { echo -e "${red}Engine kosong / gagal diunduh.${plain}"; exit 1; }

# Ganti semua URL SetupComplete.bat (github/gitee/gitlab) -> versi custom kita
sed -i "s#https://raw.githubusercontent.com/leitbogioro/Tools/master/Linux_reinstall/Windows/SetupComplete.bat#${SETUPBAT_URL}#g; s#https://gitee.com/mb9e8j2/Tools/raw/master/Linux_reinstall/Windows/SetupComplete.bat#${SETUPBAT_URL}#g; s#https://gitlab.com/leitbogioro/Tools/-/raw/main/Linux_reinstall/Windows/SetupComplete.bat#${SETUPBAT_URL}#g" "$TMP_ENGINE"

# Ganti semua URL windowsInit.sh (github/gitee/gitlab) -> versi custom kita (zero-touch password)
sed -i "s#https://raw.githubusercontent.com/leitbogioro/Tools/master/Linux_reinstall/Windows/windowsInit.sh#${WINIT_URL}#g; s#https://gitee.com/mb9e8j2/Tools/raw/master/Linux_reinstall/Windows/windowsInit.sh#${WINIT_URL}#g; s#https://gitlab.com/leitbogioro/Tools/-/raw/main/Linux_reinstall/Windows/windowsInit.sh#${WINIT_URL}#g" "$TMP_ENGINE"

# Verifikasi patch berhasil (cek DUA file: SetupComplete.bat + windowsInit.sh)
PATCH_OK=1
if grep -q "$SETUPBAT_URL" "$TMP_ENGINE"; then
    echo -e "${green}[OK] SetupComplete.bat -> password auto: $WINPASS${plain}"
else
    echo -e "${yellow}[WARN] patch SetupComplete.bat GAGAL. Password mungkin default (Teddysun.com).${plain}"
    PATCH_OK=0
fi
if grep -q "$WINIT_URL" "$TMP_ENGINE"; then
    echo -e "${green}[OK] windowsInit.sh -> zero-touch login (chntpw + AutoAdminLogon)${plain}"
else
    echo -e "${yellow}[WARN] patch windowsInit.sh GAGAL. Login pertama mungkin butuh password default.${plain}"
    PATCH_OK=0
fi
if [ "$PATCH_OK" -eq 0 ]; then
    echo -e "${yellow}Ada patch yang gagal. URL engine mungkin berubah. Lanjut? (Ctrl+C batal, Enter lanjut)${plain}"
    read -r _
fi
echo ""

bash "$TMP_ENGINE" \
    -windows "$ver" \
    -pwd "$WINPASS" \
    --bbr

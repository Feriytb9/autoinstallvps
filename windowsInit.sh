#!/bin/ash
#
# Alpine Linux use "ash" as the default shell.
# FERIYTB9 CUSTOM FORK: zero-touch password via chntpw clear + AutoAdminLogon.
# Login pertama otomatis (tanpa Teddysun.com), SetupComplete.bat set password final.

exec >/dev/tty0 2>&1

# Delete the initial script itself to prevent to be executed in the new system.
rm -f /etc/local.d/windowsConf.start
rm -f /etc/runlevels/default/local

# Install necessary components.
apk update
apk add coreutils grep sed

# Get Windows static networking configurations.
confFile="/root/alpine.config"

# Read configs from initial file.
IncDisk=$(grep "IncDisk" $confFile | awk '{print $2}')
LinuxMirror=$(grep -w "LinuxMirror" $confFile | awk '{print $2}')
alpineVer=$(grep "alpineVer" $confFile | awk '{print $2}')
IPv4=$(grep "IPv4" $confFile | awk '{print $2}')
MASK=$(grep "MASK" $confFile | awk '{print $2}')
actualIp4Subnet=$(grep "actualIp4Subnet" $confFile | awk '{print $2}')
GATE=$(grep "GATE" $confFile | awk '{print $2}')
ipDNS1=$(grep "ipDNS1" $confFile | awk '{print $2}')
ipDNS2=$(grep "ipDNS2" $confFile | awk '{print $2}')
ip6Addr=$(grep "ip6Addr" $confFile | awk '{print $2}')
ip6Mask=$(grep "ip6Mask" $confFile | awk '{print $2}')
actualIp6Prefix=$(grep "actualIp6Prefix" $confFile | awk '{print $2}')
ip6Gate=$(grep "ip6Gate" $confFile | awk '{print $2}')
ip6DNS1=$(grep "ip6DNS1" $confFile | awk '{print $2}')
ip6DNS2=$(grep "ip6DNS2" $confFile | awk '{print $2}')
DDURL=$(grep "DDURL" $confFile | awk '{print $2}')
windowsStaticConfigCmd=$(grep "windowsStaticConfigCmd" $confFile | awk '{print $2}')
Network4Config=$(grep "Network4Config" $confFile | awk '{print $2}')
Network6Config=$(grep "Network6Config" $confFile | awk '{print $2}')
DEC_CMD=$(grep "DEC_CMD" $confFile | awk '{print $2}')

# Reset configurations of repositories.
true >/etc/apk/repositories
setup-apkrepos $LinuxMirror/$alpineVer/main
setup-apkcache /var/cache/apk

# Add community mirror.
sed -i '$a\'$LinuxMirror'/'$alpineVer'/community' /etc/apk/repositories

# Synchronize time from hardware.
hwclock -s || true

# Install necessary components (+ chntpw untuk edit SAM offline).
apk update
apk add fuse gzip hdparm multipath-tools musl ntfs-3g util-linux wget xz chntpw hivex

# Start dd.
wget --no-check-certificate --report-speed=bits --tries=0 --timeout=10 --wait=5 -O- "$DDURL" | $DEC_CMD | dd of="$IncDisk" status=progress

# Get valid loop device.
loopDevice=$(echo $(losetup -f))
loopDeviceNum=$(echo $(losetup -f) | cut -d'/' -f 3)

# Make a soft link between valid loop device and disk.
losetup $loopDevice $IncDisk

# Get mapper partition.
mapperDevice=$(kpartx -av $loopDevice | grep "$loopDeviceNum" | sort -rn | sed -n '1p' | awk '{print $3}')

# Mount Windows dd partition to /mnt .
ntfs-3g /dev/mapper/$mapperDevice /mnt

# Download initiate file.
setupCompleteFile='/mnt/Users/Administrator/AppData/Roaming/Microsoft/Windows/Start Menu/Programs/Startup/SetupComplete.bat'
wget --no-check-certificate -qO "$setupCompleteFile" ''$windowsStaticConfigCmd''

# Write IPv4 static config script to setup step.
if [[ "$Network4Config" == "isStatic" && -n "$IPv4" && -n "$actualIp4Subnet" && -n "$GATE" ]]; then
	sed -ri "s/IPv4/$IPv4/g" "$setupCompleteFile"
	sed -ri "s/actualIp4Subnet/$actualIp4Subnet/g" "$setupCompleteFile"
	sed -ri "s/GATE/$GATE/g" "$setupCompleteFile"
	sed -ri "s/ipDNS1/$ipDNS1/g" "$setupCompleteFile"
	sed -ri "s/ipDNS2/$ipDNS2/g" "$setupCompleteFile"
else
	sed -ri "s/setipv4mode=on/setipv4mode=off/g" "$setupCompleteFile"
fi

# Write IPv6 static config script to setup step.
if [[ "$Network6Config" == "isStatic" && -n "$ip6Addr" && -n "$actualIp6Prefix" && -n "$ip6Gate" ]]; then
	sed -ri "s/ip6Addr/$ip6Addr/g" "$setupCompleteFile"
	sed -ri "s/actualIp6Prefix/$actualIp6Prefix/g" "$setupCompleteFile"
	sed -ri "s/ip6Gate/$ip6Gate/g" "$setupCompleteFile"
	sed -ri "s/ip6DNS1/$ip6DNS1/g" "$setupCompleteFile"
	sed -ri "s/ip6DNS2/$ip6DNS2/g" "$setupCompleteFile"
else
	sed -ri "s/setipv6mode=on/setipv6mode=off/g" "$setupCompleteFile"
fi

# =========================================================================
# FERIYTB9 CUSTOM: zero-touch login (clear password + AutoAdminLogon)
# =========================================================================
SAMHIVE="/mnt/Windows/System32/config/SAM"
SOFTHIVE="/mnt/Windows/System32/config/SOFTWARE"

if [ -f "$SAMHIVE" ]; then
	echo "[FERIYTB9] Clearing Administrator password in SAM (offline)..."
	# chntpw: 1=clear pwd, q=quit user select, y=write. Extra 'q' biar prompt sisa ke-quit (bukan hang).
	# Bungkus timeout 60s: kalaupun hang, install TETAP lanjut (anti-macet mutlak).
	printf "1\nq\ny\nq\n" | timeout 60 chntpw -u Administrator "$SAMHIVE" </dev/stdin 2>&1 | tail -6
	echo "[FERIYTB9] chntpw clear selesai."

	echo "[FERIYTB9] Set AutoAdminLogon di SOFTWARE hive..."
	# .reg header prefix WAJIB penuh: HKEY_LOCAL_MACHINE\SOFTWARE (cocok arg prefixstring reged)
	# + LimitBlankPasswordUse=0 di SYSTEM policy: IZINKAN account password-kosong dipakai autologon
	#   (default Windows =1 = BLOKIR autologon blank -> stuck di login -> SetupComplete gak jalan)
	cat > /tmp/autologon.reg <<'REGEOF'
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon]
"AutoAdminLogon"="1"
"DefaultUserName"="Administrator"
"DefaultPassword"=""
"ForceAutoLogon"="1"
REGEOF
	# -C = auto-commit (JANGAN nunggu "Save changes?" = anti-hang). timeout 60s + </dev/null jaminan.
	# POSIX-safe exit capture (ash gak support PIPESTATUS): jalanin reged tanpa pipe, redirect ke file.
	timeout 60 reged -C -I "$SOFTHIVE" 'HKEY_LOCAL_MACHINE\SOFTWARE' /tmp/autologon.reg </dev/null >/tmp/reged.log 2>&1
	REGED_RC=$?
	tail -8 /tmp/reged.log

	# LimitBlankPasswordUse=0 -> SYSTEM hive (Control\Lsa) supaya autologon blank gak diblokir.
	SYSHIVE="/mnt/Windows/System32/config/SYSTEM"
	if [ -f "$SYSHIVE" ]; then
		cat > /tmp/blankpw.reg <<'BPWEOF'
Windows Registry Editor Version 5.00

[HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Control\Lsa]
"LimitBlankPasswordUse"=dword:00000000
BPWEOF
		timeout 60 reged -C -I "$SYSHIVE" 'HKEY_LOCAL_MACHINE\SYSTEM' /tmp/blankpw.reg </dev/null >/tmp/blankpw.log 2>&1
		echo "[FERIYTB9] LimitBlankPasswordUse=0 set (exit $?)"
	fi

	# JALUR RESMI MICROSOFT: copy SetupComplete ke \Windows\Setup\Scripts\SetupComplete.cmd
	# -> Windows Setup jalanin SYSTEM SEBELUM layar login (gak butuh autologon sama sekali).
	# Dobel jalur: kalau ini kena, password keset tanpa ngandelin autologon rapuh.
	if [ -f "$setupCompleteFile" ]; then
		mkdir -p /mnt/Windows/Setup/Scripts
		cp "$setupCompleteFile" /mnt/Windows/Setup/Scripts/SetupComplete.cmd
		echo "[FERIYTB9] SetupComplete.cmd disalin ke \\Windows\\Setup\\Scripts\\ (jalur resmi SYSTEM)."
	fi

	echo "[FERIYTB9] reged autologon exit=${REGED_RC} (124=timeout/hang -> fallback hivexsh)"

	# Fallback hivexsh (pkg hivex) kalau reged gagal/timeout. Non-interaktif murni, timeout 60s.
	if command -v hivexsh >/dev/null 2>&1; then
		timeout 60 hivexsh -w "$SOFTHIVE" </dev/null 2>/dev/null <<'HIVEOF'
cd \Microsoft\Windows NT\CurrentVersion\Winlogon
setval 4
AutoAdminLogon
string:1
DefaultUserName
string:Administrator
DefaultPassword
string:
ForceAutoLogon
string:1
commit
quit
HIVEOF
		echo "[FERIYTB9] hivexsh fallback selesai (exit $?)."
	fi

	# Verifikasi autologon beneran keset (baca balik pakai hivexsh).
	if command -v hivexsh >/dev/null 2>&1; then
		VERIFY=$(timeout 30 hivexsh "$SOFTHIVE" </dev/null 2>/dev/null <<'VHIVEOF'
cd \Microsoft\Windows NT\CurrentVersion\Winlogon
lsval AutoAdminLogon
quit
VHIVEOF
)
		echo "[FERIYTB9] VERIFIKASI AutoAdminLogon = ${VERIFY:-KOSONG} (harus 1)"
	fi
else
	echo "[FERIYTB9] WARNING: SAM hive tidak ketemu di $SAMHIVE — skip, fallback ke pw image."
fi
# =========================================================================

# Umount mounted directory and loop device.
umount /mnt
kpartx -dv $loopDevice
losetup -d $loopDevice

# Reboot, the temporary intermediary system of AlpineLinux which is executing in memory will be destroyed during the power down and then server will reboot to the newly installed system immediately.
exec reboot

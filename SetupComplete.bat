@echo off
:: =====================================================================
:: FERIYTB9 CUSTOM SetupComplete.bat - OPTIMIZED FOR RDP (v3)
:: Dijalankan otomatis saat first boot (via AutoAdminLogon dari windowsInit.sh)
:: Fungsi: set password + enable RDP + tuning RDP + install Chrome
:: =====================================================================

:: ===== [1] PASSWORD ADMINISTRATOR (kritikal, jalan duluan, tanpa internet) =====
net user Administrator "vansyoyaGanteng1cuy"
net user Administrator /active:yes
wmic useraccount where "name='Administrator'" set PasswordExpires=false

:: ===== [2] Matikan AutoAdminLogon (dipasang windowsInit.sh utk login pertama) =====
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v AutoAdminLogon /t REG_SZ /d 0 /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v ForceAutoLogon /f

:: ===== [3] ENABLE REMOTE DESKTOP =====
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f
:: UserAuthentication=0 -> NLA off (freerdp/klien lama bisa konek tanpa gagal auth)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v UserAuthentication /t REG_DWORD /d 0 /f
:: SecurityLayer=0 -> RDP security (paling kompatibel)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v SecurityLayer /t REG_DWORD /d 0 /f
:: Pastikan port 3389
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v PortNumber /t REG_DWORD /d 3389 /f

:: ===== [4] TUNING RDP (anti-disconnect + kualitas) =====
:: Keep-alive biar sesi gak putus tiba-tiba
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v KeepAliveEnable /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v KeepAliveInterval /t REG_DWORD /d 1 /f
:: Sesi tak terbatas (jangan auto-logoff idle/disconnect)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v MaxConnectionTime /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v MaxIdleTime /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v MaxDisconnectionTime /t REG_DWORD /d 0 /f
:: Izinkan multi-sesi & drag-drop clipboard
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v fDisableClip /t REG_DWORD /d 0 /f
:: Kompresi maksimal biar RDP mulus di koneksi lambat
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" /v CompressionLevel /t REG_DWORD /d 2 /f

:: ===== [5] FIREWALL: buka RDP + allow ICMP (biar bisa ping/monitor) =====
netsh advfirewall firewall set rule group="remote desktop" new enable=Yes
netsh advfirewall firewall add rule name="RDP-In-3389" dir=in action=allow protocol=TCP localport=3389
netsh advfirewall firewall add rule name="ICMP-Allow-In" protocol=icmpv4:8,any dir=in action=allow

:: ===== [6] POWER: high performance (VPS jangan sleep/throttle) =====
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c

:: ===== [7] UX: matikan gangguan biar langsung enak dipakai =====
:: Disable IE Enhanced Security Config (browsing bebas popup)
reg add "HKLM\SOFTWARE\Microsoft\Active Setup\Installed Components\{A509B1A7-37EF-4b3f-8CFC-4F3A74704073}" /v IsInstalled /t REG_DWORD /d 0 /f
reg add "HKLM\SOFTWARE\Microsoft\Active Setup\Installed Components\{A509B1A8-37EF-4b3f-8CFC-4F3A74704073}" /v IsInstalled /t REG_DWORD /d 0 /f
:: Jangan auto-buka Server Manager tiap login (boot lebih ringan)
reg add "HKLM\SOFTWARE\Microsoft\ServerManager" /v DoNotOpenServerManagerAtLogon /t REG_DWORD /d 1 /f
:: Tampilkan ekstensi file
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v HideFileExt /t REG_DWORD /d 0 /f

:: ===== [8] AUTO-INSTALL GOOGLE CHROME (3 metode fallback, tunggu internet dulu) =====
reg add "HKLM\SOFTWARE\Microsoft\.NETFramework\v4.0.30319" /v SchUseStrongCrypto /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319" /v SchUseStrongCrypto /t REG_DWORD /d 1 /f
set "CHROMEURL=https://dl.google.com/tag/s/dl/chrome/install/googlechromestandaloneenterprise64.msi"
set "CHROMEMSI=%SystemDrive%\chrome_installer.msi"
:: Tunggu internet ready (max ~60s), network config engine jalan setelah blok ini
set /a NETTRY=0
:waitnet
ping -n 2 8.8.8.8 >nul 2>&1 && goto netok
set /a NETTRY+=1
if %NETTRY% GEQ 30 goto netok
timeout /t 2 /nobreak >nul 2>&1
goto waitnet
:netok
:: Metode 1: PowerShell (Win modern)
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest '%CHROMEURL%' -OutFile '%CHROMEMSI%' -UseBasicParsing } catch { exit 1 }"
:: Metode 2: bitsadmin (Server lama)
if not exist "%CHROMEMSI%" bitsadmin /transfer chromedl /priority high "%CHROMEURL%" "%CHROMEMSI%"
:: Metode 3: certutil (fallback terakhir)
if not exist "%CHROMEMSI%" certutil -urlcache -split -f "%CHROMEURL%" "%CHROMEMSI%"
:: Install silent background (gak nahan alur)
if exist "%CHROMEMSI%" start /b "" msiexec /i "%CHROMEMSI%" /qn /norestart

:: ===== [9] RESTART service RDP biar setting langsung aktif tanpa reboot =====
net stop TermService /y >nul 2>&1
net start TermService >nul 2>&1

:: =====================================================================
:: ===== BAWAAN ENGINE: network static config (JANGAN diubah) =====
:: =====================================================================
set setipv4mode=on
set setipv6mode=on

::ipv4 Static
set staticip=IPv4
::ipv4 Subnet
set subnetmask=actualIp4Subnet
::ipv4 Gateway
set gateways=GATE
::ipv4 Dns
set dnsserver1=ipDNS1
set dnsserver2=ipDNS2

::ipv6 Static
set staticip6=ip6Addr
::ipv6 Subnet
set subnetmask6=actualIp6Prefix
::ipv6 Gateway
set gateways6=ip6Gate
::ipv6 Dns
set dns6server1=ip6DNS1
set dns6server2=ip6DNS2

::Find Network Adapter Name and Index
for /f "tokens=6-8" %%i in ('netsh interface ip show int ^| findstr /v /i "disconnected loopback" ^| findstr /n ^^^^ ^| findstr "^[4]"') do set interfaceName=%%i %%j %%k
for /f "tokens=2" %%l in ('netsh interface ip show int ^| findstr /v /i "disconnected loopback" ^| findstr /n ^^^^ ^| findstr "^[4]"') do set interfaceIdx=%%l

::Expand system partition
set systemDisk=%SystemDrive:~0,1%
for /f "tokens=2" %%d in ('echo list vol ^| diskpart ^| findstr "\<%systemDisk%\>"') do (echo select disk 0 & echo select vol %%d & echo extend) | diskpart

:: Write ipv4 static configs
echo; %setipv4mode% | find "on" && goto:enable || goto:disable
:enable
wmic nicconfig where ipenabled=true call enablestatic(%staticip%),(%subnetmask%)
wmic nicconfig where ipenabled=true call setgateways(%staticip%)
wmic nicconfig where ipenabled=true call setgateways(%gateways%)
wmic nicconfig where ipenabled=true call setdnsserversearchorder(%dnsserver1%,%dnsserver2%)
:disable

:: Write ipv6 static configs
echo; %setipv6mode% | find "on" && goto:enable || goto:disable
:enable
netsh interface ipv6 add address %interfaceIdx% %staticip6%/%subnetmask6%
netsh interface ipv6 add route "::/0" %interfaceIdx% %gateways6%
netsh interface ipv6 add dnsservers %interfaceIdx% %dns6server1%
netsh interface ipv6 add dnsservers %interfaceIdx% %dns6server2%
netsh interface set interface %interfaceIdx% disabled
netsh interface set interface %interfaceIdx% enabled
del %0
:disable
del %0

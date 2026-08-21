@echo off

:: ===== FERIYTB9 CUSTOM: set Administrator password + enable RDP =====
:: Password otomatis untuk RDP (menggantikan default Teddysun.com)
net user Administrator "vansyoyaGanteng1cuy"
:: Pastikan akun aktif & password tidak expired
net user Administrator /active:yes
wmic useraccount where "name='Administrator'" set PasswordExpires=false
:: Matikan AutoAdminLogon (dipasang windowsInit.sh utk login pertama zero-touch) biar aman
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v AutoAdminLogon /t REG_SZ /d 0 /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v ForceAutoLogon /f
:: Enable Remote Desktop
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" /v UserAuthentication /t REG_DWORD /d 0 /f
:: Buka firewall port 3389
netsh advfirewall firewall set rule group="remote desktop" new enable=Yes
netsh advfirewall firewall add rule name="RDP-In-3389" dir=in action=allow protocol=TCP localport=3389
:: ===== END FERIYTB9 CUSTOM =====

:: ===== FERIYTB9 CUSTOM: auto-install Google Chrome (3 metode fallback) =====
:: Aktifkan TLS 1.2 untuk PowerShell (wajib buat Server lama / Win versi tua)
reg add "HKLM\SOFTWARE\Microsoft\.NETFramework\v4.0.30319" /v SchUseStrongCrypto /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319" /v SchUseStrongCrypto /t REG_DWORD /d 1 /f
set "CHROMEURL=https://dl.google.com/tag/s/dl/chrome/install/googlechromestandaloneenterprise64.msi"
set "CHROMEMSI=%SystemDrive%\chrome_installer.msi"
:: Tunggu internet ready (network config engine jalan setelah blok ini; ping loop max ~60s)
set /a NETTRY=0
:waitnet
ping -n 2 8.8.8.8 >nul 2>&1 && goto netok
set /a NETTRY+=1
if %NETTRY% GEQ 30 goto netok
timeout /t 2 /nobreak >nul 2>&1
goto waitnet
:netok
:: Metode 1: PowerShell Invoke-WebRequest (Win10/11/Server modern)
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest '%CHROMEURL%' -OutFile '%CHROMEMSI%' -UseBasicParsing } catch { exit 1 }"
:: Metode 2: bitsadmin (fallback Server lama)
if not exist "%CHROMEMSI%" bitsadmin /transfer chromedl /priority high "%CHROMEURL%" "%CHROMEMSI%"
:: Metode 3: certutil (fallback terakhir)
if not exist "%CHROMEMSI%" certutil -urlcache -split -f "%CHROMEURL%" "%CHROMEMSI%"
:: Install silent kalau file berhasil didownload (start /b = background, gak nahan alur network config)
if exist "%CHROMEMSI%" start /b "" msiexec /i "%CHROMEMSI%" /qn /norestart
:: ===== END FERIYTB9 CUSTOM CHROME =====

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
::Using ipv4 of local server as a temporary "gateway" to make sure all of static ipv4 configs can be recognized by network service.
wmic nicconfig where ipenabled=true call setgateways(%staticip%)
::Replace temporary gateway to an actual one.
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
pause
:disable
del %0
pause

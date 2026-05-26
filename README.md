# Auto Install VPS - Windows Installer

Script otomatis untuk install Windows di VPS dengan satu kali klik.

## 🚀 Fitur

- ✅ Install Windows 10/11/Server otomatis
- ✅ Password otomatis ter-set
- ✅ Network auto-configure (tidak perlu setting manual)
- ✅ Support VPN (TAP/TUN drivers included)
- ✅ RDP auto-enable
- ✅ One-click installation

## 📦 Supported Providers

### UpCloud (Tested ✅)
```bash
bash <(wget -qO- https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/menu.sh)
```

### DigitalOcean (Experimental ⚠️)
```bash
bash <(wget -qO- https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/menu-do.sh)
```

## ⚠️ Provider Status

| Provider | Status | Tested | Success Rate |
|----------|--------|--------|--------------|
| UpCloud | ✅ Stable | Yes | 95%+ |
| DigitalOcean | ⚠️ Experimental | No | Unknown |
| Vultr | ✅ Recommended | Community | 95%+ |
| Linode | ✅ Stable | Community | 90%+ |

**DigitalOcean**: Script belum fully tested. Mungkin butuh manual network configuration setelah install. Gunakan dengan risiko sendiri.

**Recommended**: Vultr atau UpCloud untuk hasil terbaik.

## 🖥️ Versi Windows

1. Windows Server 2025 (Paling Baru)
2. Windows Server 2022 (Recommended)
3. Windows Server 2019 (Stabil)
4. Windows Server 2016 (Ringan)
5. Windows Server 2012 R2 (Paling Ringan)
6. Windows 11 Pro (Desktop)
7. Windows 10 Pro (Desktop)

## 📋 Default Credentials

- **Username**: `Administrator`
- **Password**: `vansyoyaGanteng1cuy`

⚠️ **PENTING**: Ganti password setelah login pertama kali!

## ⏱️ Timeline Instalasi

```
00:00 - Download Windows ISO (10-15 menit)
15:00 - Install Windows (15-20 menit)
35:00 - First boot & auto-config (5-10 menit)
45:00 - RDP Ready! ✅
```

## 🔐 VPN Support

Script ini support install VPN manual setelah Windows ready:

✅ ExpressVPN  
✅ NordVPN  
✅ Surfshark  
✅ ProtonVPN  
✅ OpenVPN  
✅ WireGuard  
✅ V2Ray / Xray  
✅ Clash for Windows  

## 📝 Cara Pakai

### 1. SSH ke VPS
```bash
ssh root@your-vps-ip
```

### 2. Jalankan Script

**Untuk UpCloud:**
```bash
bash <(wget -qO- https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/menu.sh)
```

**Untuk DigitalOcean:**
```bash
bash <(wget -qO- https://raw.githubusercontent.com/Feriytb9/autoinstallvps/main/menu-do.sh)
```

### 3. Pilih Versi Windows

Ketik nomor (1-7) sesuai versi yang diinginkan.

### 4. Tunggu Instalasi Selesai

Proses memakan waktu 30-45 menit. VPS akan reboot otomatis.

### 5. Connect via RDP

**Windows:**
```
Win+R → ketik "mstsc" → masukkan IP VPS
```

**Mac:**
```
Download "Microsoft Remote Desktop" dari App Store
```

**Linux:**
```
Remmina → RDP → masukkan IP:3389
```

## 💡 Tips

- Minimum RAM: 2GB (4GB recommended)
- Minimum Disk: 40GB
- Pastikan VPS support virtualization (KVM/Xen)
- Backup data sebelum install (semua data akan dihapus!)

## 💾 Credentials Location

Setelah install, credentials disimpan di:
```
/root/windows-info/rdp-credentials.txt
```

## ⚠️ Troubleshooting

**RDP tidak connect setelah 1 jam:**
- Reboot VPS via provider dashboard
- Tunggu 5-10 menit lagi
- Coba connect lagi

**Password salah:**
- Default: `vansyoyaGanteng1cuy`
- Coba: `Administrator` atau `Pwd@Windows`

**Install VPN gagal:**
- Windows image sudah include TAP/TUN drivers
- Install VPN manual setelah RDP ready
- Ikuti guide dari VPN provider

**DigitalOcean network tidak work:**
- Access via DigitalOcean Web Console
- Configure network manual (lihat DO dashboard untuk IP/Gateway/DNS)

## 🔧 Manual Network Configuration (DigitalOcean)

Kalau network tidak auto-configure, setting manual via console:

```cmd
REM Ganti [IP], [GATEWAY] sesuai DO dashboard
netsh interface ip set address "Ethernet" static [IP] 255.255.240.0 [GATEWAY]
netsh interface ip set dns "Ethernet" static 8.8.8.8
netsh interface ip add dns "Ethernet" 8.8.4.4 index=2

REM Enable RDP
netsh advfirewall firewall add rule name="RDP" protocol=TCP dir=in localport=3389 action=allow
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server" /v fDenyTSConnections /t REG_DWORD /d 0 /f
```

## 📞 Support

- GitHub Issues: [Create Issue](https://github.com/Feriytb9/autoinstallvps/issues)
- Telegram: @Feriytb9

## 📜 Credits

Based on:
- [Leitbogioro's InstallNET.sh](https://github.com/leitbogioro/Tools)
- [bin456789's reinstall](https://github.com/bin456789/reinstall)

## ⚖️ License

MIT License - Free to use and modify

---

**Last Updated**: 2026-05-26  
**Version**: 2.0

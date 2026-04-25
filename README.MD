# DMCPA10W - Things of Interest

**Product Page:**
- https://www.dualav.com/product/car/car-stereos/dmcpa10w/
**Firmware:**
- https://www.dualav.com/wp-content/uploads/2024/05/DMCPA10W-2403202.rar

## Device Identity
- **Retail Brand:** Dual DMCPA10W
- **Manufacturer:** Namsung Electronics (in AA config) / AVA Enterprises Inc (in iAP2 config)
- **OEM Software:** Techwin (techwin/dmcpa10w_cfg)
- **SDK Branch:** CUST/techwin_Pioneer_KB021_WebLink (also builds for Pioneer!)
- **Platform Codename:** Gemini (disc variant)
- **Build Date:** 2024-03-26
- **Customer Version:** DMCPA10W-240312
- **SDK Version:** 54.0.20.0.2.6.1.0
- **SW Version:** 2.1.8
- **Display:** 1024x600 IPS
- **Firmware File:** ISPBOOOT.BIN (same format used by Podofo, Carpuride, Cheerdriving etc)

## Hardware
- **SoC:** Sunplus SPHE8388 "Gemini" ARM 32-bit
- **OS:** Bare Linux (NOT Android)
- **Kernel:** Linux 4.9.217
- **WiFi:** Realtek RTL8821CS (5GHz capable)
- **Bluetooth:** Present (RTL based)
- **MFi Auth Chip:** Present, connected via I2C at address 0x20/0x22 (iacp_i2c driver)
- **MCU:** Communicates via /dev/ttyS1
- **Display Interface:** LVDS (up to 1920x1080 capable per SPHE8368 datasheet)
- **Audio:** 4.1 channel DAC, 6 channel ADC input

## Firmware Structure (ISPBOOOT.BIN)
```
Offset      Size      Contents
0x10000     ~426KB    U-Boot x3 copies (redundant)
0x1D9800    ~2.5MB    eCos RTOS (handles disc/ISP layer)
0x452C00    ~4MB      Linux Kernel 4.9.217
0x83F000    ~2MB      rootfs squashfs (squashfs-root)
0xA3E000    ~238KB    opt squashfs (squashfs-root-0, just libstdc++)
0xA79000    ~46MB     spsdk squashfs (squashfs-root-1, Qt/SDK)
0x3672000   ~48MB     spapp squashfs (squashfs-root-2, UI app)
0x741FC00             ISP flash scripts
```

## Partition Map (from ISP script)
```
ecos=4M | kernel=4608K | rootfs=3456K | opt=384K
spsdk=50M | spapp=48M | nvm=16M | pq=128K
logo=2432K | tcon=128K | iop_car=256K | runtime_cfg=1M | vi=128K
```

## Squashfs Layer Architecture
```
squashfs-root    → / (base Linux, init, busybox, telnetd)
squashfs-root-1  → /usr/local (Sunplus SDK, Qt, drivers, services)
squashfs-root-2  → /application (Techwin/Dual OEM UI app)
NVM              → /media/flash/nvm (writable, survives firmware updates)
Runtime          → /tmp/sp/ (tmpfs overlay, created at boot)
```
Higher layers override lower layers at runtime.

## Security & Root Access
- **Root password:** NONE (empty)
- **Shell:** /bin/ash (busybox)
- **ro.debuggable:** 1 (debug mode ON by default)
- **ro.debug.by.net:** 0 (flip to 1 may enable network debug)
- **UART:** ttyS0 spawns root shell automatically (inittab)
- **telnetd:** Binary present at /usr/sbin/telnetd, NOT started by default

## WiFi AP Config (softap.conf)
```
SSID:     DEMO-WiFi-AP (likely overwritten on first boot)
Password: 88888888
Channel:  149 (5GHz)
Security: WPA2-PSK
```

## Boot Process
1. eCos RTOS handles ISP/disc layer
2. U-Boot loads Linux kernel
3. init.rc runs sys_setup.sh (copies /etc to tmpfs overlay)
4. SDK layer (squashfs-root-1) initializes via sdkinfo.rc
5. App layer (squashfs-root-2) initializes via appinfo.rc
6. WiFi AP starts (startup_wifiap.sh)
7. Launcher starts appman (the main UI binary)

## Main Application (siba)
- **Binary:** /application/siba/bin/appman (682KB monolithic)
- **Framework:** Qt5 on DirectFB
- **Architecture:** Plugin based

## Plugins (siba/plugins/)
```
libandroidauto.so   Android Auto host
libcarplay.so       Apple CarPlay host
libbtphone.so       Bluetooth phone/HFP
libbtaudio.so       Bluetooth audio/A2DP
libtuner.so         FM/AM radio
libcamera.so        Backup camera
libmplayer.so       Media player
libsettings.so      Settings UI
libhome.so          Home screen
libinitial.so       Initialization
libdevicelist.so    Device list
libaux.so           AUX input
libaudset.so        Audio settings
libtestmode.so      Factory/test mode (has embedded PNG UI assets)
libmcuupdate.so     MCU firmware update
libmonitoroff.so    Display off/sleep
libshallowsleep.so  Shallow sleep
libsourceoff.so     Source off
```

## CarPlay / Android Auto Implementation
- AA and CarPlay servers compiled against Android NDK shim libraries
  (libcutils, libcorkscrew, libutils etc ported to Linux by Sunplus)
- MFi auth handled by libapple_authclient.so talking to iacp_i2c hardware chip
- AA uses certificate/key table for Google auth (getClientCert, getPrivKey, getRootCert)
- DBus namespace: com.techwin.Plugin.*

## Hidden / Disabled Features

### Telnetd (needs init.rc mod)
```sh
service telnetd /usr/sbin/telnetd -l /bin/ash -F
    console
    user root
    class normal_start
```

### Network Debug (needs default.prop flip)
```
ro.debug.by.net=0  →  ro.debug.by.net=1
```

### Factory/Test Mode (libtestmode.so)
- Triggered by: onEnterAutoTestMode DBus call
- DBus: dbus-send --session --dest=com.techwin.Plugin.AppPlugin /1.0 com.techwin.Plugin.AppPlugin.onEnterAutoTestMode
- Features: BT RF test, audio test, display test, factory reset, version read

### Autolink Screen Mirroring
- Server: /usr/local/bin/autolink_server (present, disabled)
- Trigger: setprop ro.autolinkservices.start 1
- Config needs fixing: resolution set to 800x480 (should be 1024x600)
- Touch type set to resistive (should be capacitive/1)
- Phone app: "Autolink" on Play Store by 凌阳成芯科技（成都）有限公司 (Sunplus Chengdu)
- Protocol: USB AOA + WiFi P2P (P2P currently disabled in config)
- Limitation: 30fps, DRM content won't work

** Embedded APK download URL ***
- http://support.autolink.top/Autolink.apk

### WebLink (Pioneer protocol)
- Config files present (iap2_web_link_config.xml, aoa_weblink.xml)
- Binary NOT present in firmware - stripped out for this SKU
- Apppears was possibly part of Pioneer_KB021 SDK branch?

### iOS Mirror
- iosmirrorserver starts as part of accessory stack
- /usr/local/bin/iosmirror_server

## Modding Notes
- WIP

### Repack Command
```bash
mksquashfs squashfs-root-modified/ rootfs_new.squashfs \
    -comp gzip -b 32768 -noappend -no-xattrs \
    -force-uid 0 -force-gid 0
```

### Patch Command (fast, use this not bs=1)
```bash
dd if=rootfs_new.squashfs of=ISPBOOOT.BIN bs=4096 seek=2111 conv=notrunc
```

### Flashing
- Put ISPBOOOT.BIN on USB/SD card root
- Boot unit - ISP script auto-detects and flashes
- No special tool needed

### NVM Trick (post-root, no reflash needed)
launcher.sh has commented line:
```sh
# export SIBA_DIR=/media/flash/nvm/siba
```
Uncomment to run custom siba from writable NVM partition.
Drop modified siba there, edit launcher.sh, restart - no reflash needed.

## Platform Ecosystem
Seems likely the same ISPBOOOT.BIN format used by:
- Podofo (manufactured by Cheerdriving)
- Carpuride
- Joyeauto
- Road Top (explicitly advertises "Linux-based")
- IDCORE
- Cartreque (1024x600 IPS, likely same platform)

Default WiFi credentials across ecosystem:
- Password: 88888888 (consistent across Podofo, Cheerdriving, this unit)
- Debug SSID seen on Podofo: ConnectBoxWiFi-Debug

## Display
- SPHE8388 LVDS supports up to 1920x1080
- Kernel has psu_display_lvdsif driver with runtime sysfs interface
- Display timings baked into kernel (gemini_8368_U_defconfig)
- Runtime config changes possible via /sys/class/display/ (confirm on live device)
- Autolink config hardcoded to 800x480 - needs updating for correct scaling

## IAP2 / MFi Notes
- Manufacturer in iAP2 config: AVA Enterprises, Inc
- Serial number hardcoded: 1233FC4BBCACFC81 (will be the same across all units, at least Dual brand.)
- ProductPlanUUID: e62811ec
- MFi chip on I2C bus, driver: iacp_i2c.ko
- Supports: iAP2 over USB, iAP2 over Bluetooth, iAP2 over CarPlay, Baidu CarLife protocol

## Rough Security Assessment
- No obvious malware or phone-home URLs found
- Only China domain found: kun.zhou@sunmedia.com.cn (developer email in comment)
- Baidu CarLife strings are protocol definitions only, no apparent network calls

# LineageOS 24.0 (Android 17) Device Tree for Samsung Galaxy Tab A 10.1 with S Pen LTE (SM-P585Y / gtanotexllte)

Mainline Linux 7.3 port for **SM-P585Y (`gtanotexllte`)**, built on top of
Alessandro Fontana's `gtaxlwifi` (SM-T580) and ElDavoo's `gtaxllte` (SM-T585)
LineageOS 24.0 ports.

## Key Hardware Support
- **SoC / RAM**: Exynos 7870, **3 GiB RAM** (`memory@80000000` size `0x80000000`)
- **GPS / GNSS**: Exynos 7870 integrated KEPLER K140 GNSS (`open-exynos-gnss` + open firmware: GPS, GLONASS, BeiDou, Galileo + OSNMA, A-GPS) backed by open-source Shannon 315 modem (`shannond`) at 3 GiB reserved-memory offsets (`0xeffff000..0xf8000000`)
- **USB OTG**: SM5703 MUIC + charger 5V VBUS boost + `dwc3` OTG host mode + `android.hardware.usb.host.xml` / `android.hardware.usb.accessory.xml` + USB serial/audio/Ethernet host drivers
- **Wi-Fi 5 GHz & Wi-Fi Direct + Bluetooth**: Stock SM-P585 Qualcomm QCA9377 firmware (`ath10k` SDIO + QCA H4/IBS UART)
- **S Pen**: Wacom W9019 EMR digitizer on `hsi2c4` (`0x56`) via mainline `wacom_w9000` driver with pressure + tilt + hover + pen-garage switch (`gpa2-5`)
- **Display**: HX8279-D 1200x1920 with SM-P585 panel timing (`hsync=30`, 997 Mbps DSI) and dynamic `lcdtype` detection in `gtaxl-loader`
- **Repartition / OTA**: Dynamic-LBA `gtaxl-gpt` and `gtanotexl-ota.sh` supporting SM-P585Y regional PIT layouts (including `CP_DEBUG`) without touching `p1-p18`, `CACHE`, or `HIDDEN`

# WukongPi H3 (Allwinner H3, SD boot)
BOARD_NAME="WukongPi H3"
BOARD_VENDOR="WukongPi"
BOARDFAMILY="sun8i"
BOARD_MAINTAINER="guimoyun"
INTRODUCED="2026"
BOOTCONFIG="wukongpih3_defconfig"
BOOT_FDT_FILE="allwinner/sun8i-h3-wukongpi.dtb"
MODULES_CURRENT="g_serial"
MODULES_BLACKLIST="sunxi_cedrus"
DEFAULT_OVERLAYS="usbhost2 usbhost3"
DEFAULT_CONSOLE="serial"
HAS_VIDEO_OUTPUT="no"
SERIALCON="ttyS0"
KERNEL_TARGET="current"
KERNEL_TEST_TARGET="current"
PACKAGE_LIST_BOARD="rfkill"

# XR819 provides SDIO Wi-Fi. UART1 remains available on the expansion header.
function wukongpih3_enable_xradio_workarounds() {
	/usr/bin/systemctl enable xradio_unload.service xradio_reload.service
}

function post_family_tweaks_bsp__wukongpih3_xradio() {
	run_host_command_logged cat <<- 'xradio_unload' > "${destination}"/etc/systemd/system/xradio_unload.service
		[Unit]
		Description=Unload xradio module on sleep
		Before=sleep.target

		[Service]
		Type=oneshot
		ExecStart=-/usr/sbin/rmmod xradio_wlan

		[Install]
		WantedBy=sleep.target
	xradio_unload

	run_host_command_logged cat <<- 'xradio_reload' > "${destination}"/etc/systemd/system/xradio_reload.service
		[Unit]
		Description=Reload xradio module on resume
		After=suspend.target

		[Service]
		Type=oneshot
		ExecStart=-/usr/sbin/modprobe xradio_wlan

		[Install]
		WantedBy=suspend.target
	xradio_reload

	postinst_functions+=("wukongpih3_enable_xradio_workarounds")
}

# Keep the XR819 driver. Other USB Wi-Fi devices use upstream drivers.
KERNEL_DRIVERS_SKIP+=(
	driver_generic_bring_back_ipx
	driver_wifi_injection
	driver_mt7921u_add_pids
	driver_rtl8152_rtl8153
	driver_rtl8189ES
	driver_rtl8189FS
	driver_rtl8192EU
	driver_rtl8811_rtl8812_rtl8814_rtl8821
	driver_rtl8812EU_rtl8822EU
	driver_rtl8811CU_rtl8821C
	driver_rtl8188EU_rtl8188ETV
	driver_rtl88x2bu
	driver_rtw88
	driver_rtl8852bs
	driver_rtl88x2cs
	driver_rtl8822cs_bt
	driver_rtl8723DS
	driver_rtl8723DU
	driver_uwe5622
	driver_rtl8723cs
)

# XR819 Wi-Fi 配置

悟空派 H3 Zero 板载无线芯片是 XR819，仅支持 2.4 GHz。当前镜像已包含 wpa_supplicant 和 XR819 固件。先运行 `iw dev` 确认接口名称；以下示例假设接口为 `wlan0`，名称不同则替换所有 `wlan0`。

以 root 执行。若没有有线网络，先通过 UART 登录并确认 XR819 驱动和固件已加载：

```bash
rfkill unblock wifi
install -d -m 0755 /etc/wpa_supplicant
```

输入网络名称和密码生成配置。下例不把密码写进 shell 历史，也不会在终端回显：

```bash
read -r -p '2.4GHz Wi-Fi 名称: ' wifi_ssid
read -r -s -p 'Wi-Fi 密码: ' wifi_password
printf '\n'
if ! (
  set -o pipefail
  umask 077
  printf '%s\n' "$wifi_password" | wpa_passphrase "$wifi_ssid" |
    sed '/^[[:space:]]*#psk=/d' > /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
); then
  unset wifi_password wifi_ssid
  printf '无法生成 Wi-Fi 配置，请检查网络名称和命令输出。\n' >&2
else
  unset wifi_password wifi_ssid
  chmod 600 /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
fi
```

为 wlan0 启用 DHCP：

```bash
cat > /etc/systemd/network/25-wlan0.network <<'NETWORK'
[Match]
Name=wlan0

[Network]
DHCP=yes
NETWORK
systemctl enable --now wpa_supplicant@wlan0.service
systemctl enable --now systemd-networkd.service
networkctl reload
networkctl reconfigure wlan0
```

Debian 的 `wpa_supplicant@.service` 会读取 `/etc/wpa_supplicant/wpa_supplicant-%I.conf`，所以接口为 wlan0 时，配置文件名应为 `wpa_supplicant-wlan0.conf`。

运行 `iw dev wlan0 link`、`ip -br addr` 和 `resolvectl status` 检查连接。若没有地址，检查 `systemctl status wpa_supplicant@wlan0 systemd-networkd`；若固件加载失败，检查 `journalctl -k | grep -Ei 'xradio|xr819|firmware'`。

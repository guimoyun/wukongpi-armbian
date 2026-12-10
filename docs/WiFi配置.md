# XR819 Wi-Fi 配置

先运行 `iw dev`，确认接口名称。以下示例使用 `wlan0`。
如果名称不同，请替换所有 `wlan0`。

以 root 执行：

```sh
rfkill unblock wifi
install -d -m 0755 /etc/wpa_supplicant
# 替换网络名称。命令会提示输入密码。
wpa_passphrase '你的2.4GHz网络名称' > /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
# 删除文件中的明文密码注释。
sed -i '/^[[:space:]]*#psk=/d' /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
chmod 600 /etc/wpa_supplicant/wpa_supplicant-wlan0.conf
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

运行 `iw dev wlan0 link`、`ip -br addr` 和 `resolvectl status` 检查连接。
XR819 仅支持 2.4GHz，不支持 5GHz 网络。
若固件加载失败，检查 `journalctl -k | grep -Ei 'xradio|xr819|firmware'`。

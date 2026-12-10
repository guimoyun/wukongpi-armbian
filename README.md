# 悟空派 H3 Zero Armbian

此仓库只提供悟空派全志 H3 Zero 的板级配置。构建脚本固定使用 `wukongpih3`、Debian Bookworm、current 内核和 SD 卡启动配置。

板载无线芯片是 XR819。仓库包含 XR819 固件、H3 设备树和 U-Boot 板级补丁，不包含 AP6212 或其他板型配置。

## 构建

在 Ubuntu 22.04/24.04 或 Debian 12/13 的 x86-64 主机上运行：

```bash
git clone https://github.com/guimoyun/wukongpi-armbian.git
cd wukongpi-armbian
./build-wukongpih3.sh
```

Armbian 官方框架会固定拉取到已验证的提交。框架自动安装所需依赖。构建源码位于 `.build/armbian-build/`，镜像位于 `.build/armbian-build/output/images/`，日志保存在 `output/wukongpih3-build.log`。

脚本不接受板型参数，构建命令固定为 `BOARD=wukongpih3`。本仓库不提供其他板型配置。

## 硬件与刷写

板载无线为 XR819，支持 2.4 GHz。参考 [硬件核对](docs/硬件核对.md)、[刷写说明](docs/烧录说明.md)、[Wi-Fi 配置](docs/WiFi配置.md) 和 [上电验证清单](docs/上电验证.md)。实体板验证需要由使用者完成。

本仓库只保留悟空派板级文件和构建入口。构建时下载的 Armbian 官方源码属于通用构建框架，不作为本仓库维护的其他板型配置。

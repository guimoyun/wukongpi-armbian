# 悟空派 H3 Zero Armbian

此仓库只面向悟空派全志 H3 Zero，包含专用板级配置、补丁、构建入口，以及固定版本的 Armbian Build 框架源码快照；不提供其他板型的构建入口。构建脚本固定使用 `wukongpih3`、Debian Bookworm、current 内核和 SD 卡启动配置。

板载无线芯片是 XR819。仓库包含 XR819 固件、H3 设备树和 U-Boot 板级补丁，不包含 AP6212 或其他板型配置。

已构建镜像和校验文件见 [GitHub Releases](https://github.com/guimoyun/wukongpi-armbian/releases)。

## 构建

在 Ubuntu 22.04/24.04 或 Debian 12/13 的 x86-64 主机上运行：

```bash
git clone https://github.com/guimoyun/wukongpi-armbian.git
cd wukongpi-armbian
./build-wukongpih3.sh
```

仓库内的 `vendor/armbian-build-91816c9.tar.xz` 是官方 Armbian Build 框架的固定源码快照，构建时会校验并解压，不再联网克隆该框架。框架提交和校验值见 [`vendor/README.md`](vendor/README.md)。

首次构建仍需联网获取 Linux 和 U-Boot 源码、Debian 根文件系统、软件包和主机依赖。网络中断时，尚未下载的输入仍会导致构建失败；在同一台主机重试时，保留整个 `.build/armbian-build/` 目录可复用已经下载的源码和缓存。本仓库包含的是 Armbian 构建框架源码，不是所有构建输入的完整离线包。真正断网构建还需要预先准备源码、根文件系统、软件包和主机依赖，体积会远大于本仓库。

构建源码位于 `.build/armbian-build/`，镜像位于 `.build/armbian-build/output/images/`，日志保存在 `output/wukongpih3-build.log`。

脚本不接受板型参数，构建命令固定为 `BOARD=wukongpih3`。本仓库不提供其他板型配置。

## 硬件与刷写

板载无线为 XR819，支持 2.4 GHz。参考 [硬件核对](docs/硬件核对.md)、[刷写说明](docs/烧录说明.md)、[Wi-Fi 配置](docs/WiFi配置.md) 和 [上电验证清单](docs/上电验证.md)。实体板验证需要由使用者完成。

本仓库只提供悟空派板级配置和构建入口。`vendor/` 内的上游 Armbian 框架是固定版本源码快照；构建时只保留悟空派板型配置。

# 悟空派 H3 Zero Armbian

本仓库只构建悟空派 H3 Zero（全志 Allwinner H3、32 位 armhf、SD 卡启动）。无线芯片是 **XR819**，不是 AP6212，也没有本仓库支持的蓝牙功能。镜像使用 Armbian sunxi H3 内核，并包含悟空派专用设备树、U-Boot 配置和板级包；系统型号显示为 **WukongPi H3 Zero**，不是 Orange Pi Zero。

## 快速构建

构建主机使用 x86-64 Ubuntu 22.04/24.04 或 Debian 12/13，并保持联网。使用具有 sudo 权限的普通账号运行，框架会按需安装主机依赖：

```sh
git clone https://github.com/guimoyun/wukongpi-armbian.git
cd wukongpi-armbian
./build-wukongpih3.sh
```

默认生成 Debian 12 Bookworm。需要 Debian 13 Trixie 时运行：

```sh
./build-wukongpih3.sh trixie
```

两个版本都使用悟空派专用的 `wukongpih3` 板型和同一套 H3/XR819 配置。脚本只允许 `bookworm` 和 `trixie` 两个发行版参数；不要改成 Orange Pi Zero 的板型来构建悟空派。Debian 12 镜像已在实体板验证，Debian 13 Trixie 已完成镜像构建及启动文件、设备树、XR819 驱动和固件检查，尚待实体板启动与外设验证。下载见 [Debian 13 预发布](https://github.com/guimoyun/wukongpi-armbian/releases/tag/v1.1.0-trixie)。

成功后，未压缩镜像在 `.build/armbian-build/output/images/`；Bookworm 和 Trixie 分别记录在 `output/wukongpih3-bookworm-build.log`、`output/wukongpih3-trixie-build.log`。已发布镜像和校验文件见 [GitHub Releases](https://github.com/guimoyun/wukongpi-armbian/releases)。

## 源码与联网要求

仓库内的 `vendor/armbian-build-91816c9.tar.xz` 是官方 Armbian Build 框架的固定源码快照。构建脚本会先校验 SHA-256，再解压本地快照；提交号和校验值见 [vendor/README.md](vendor/README.md)。

这不等于完整离线构建包。首次构建仍需联网取得 Linux 与 U-Boot 源码、Debian 根文件系统、软件包及主机依赖。网络中断时，尚未缓存的输入仍可能导致构建失败；在同一台主机重试时，保留整个 `.build/armbian-build/` 可复用已有源码和缓存。完全断网构建还需另行准备这些输入。

## 硬件验证状态

悟空派实体板已从 SD 卡启动，系统识别为 WukongPi H3 Zero，运行 6.18.67-current-sunxi；以太网正常，XR819 驱动和固件加载成功，2.4 GHz Wi-Fi 已确认运行正常。按键输入设备和 USB Host 控制器已枚举。LED 实际亮色、按键实体操作以及插入 USB 外设后的读写，仍需按[上电验证清单](docs/上电验证.md)做实体检查。硬件引脚依据和已确认结果见[硬件核对](docs/硬件核对.md)。

## 文档

- [刷写说明](docs/烧录说明.md)：镜像校验、写卡、首次登录。
- [XR819 Wi-Fi 配置](docs/WiFi配置.md)：连接 2.4 GHz 无线网络。
- [上电验证清单](docs/上电验证.md)：串口、Wi-Fi、LED、按键和 USB 检查。
- [硬件核对](docs/硬件核对.md)：原理图引脚映射及验证状态。
- [维护与排错](docs/维护说明.md)：板级文件位置、固定版本、常见问题和更新注意事项。

## 仓库范围

仓库只维护悟空派板级配置和构建入口。Armbian 上游源码快照保存在 `vendor/`；构建脚本在本地临时工作树中删除其他可选板型配置，再复制本仓库唯一的悟空派配置后编译。

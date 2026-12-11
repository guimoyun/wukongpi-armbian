# 固定版本的 Armbian Build 框架

此归档来自官方 Armbian Build 仓库：

- 上游：<https://github.com/armbian/build>
- 固定提交：`91816c9884c363748a648c9d5695afb26e9f7c49`
- 归档：`armbian-build-91816c9.tar.xz`
- SHA-256：`3af82dc5c49387c853ace0fb5ea64476cfef2695fb4163fde4c7755cada63f09`

在仓库根目录校验归档：

```sh
sha256sum -c vendor/armbian-build-91816c9.tar.xz.sha256
```

构建脚本从本地归档解压框架，不会在构建时重新克隆 Armbian Build。随后会删除临时工作树中可选择的上游板型配置，并只复制本仓库的悟空派 H3 板型配置再构建。

该归档不包含完整构建输入。Linux、U-Boot 源码、Debian 根文件系统、软件包和部分主机工具仍需单独下载；断网环境需要另行准备这些缓存。

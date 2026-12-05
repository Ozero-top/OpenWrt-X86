# ZeroWrt x86-64 固件

ZeroWrt 是基于 OpenWrt 25.12.6 主线（上游 `64900e7`）构建的 x86-64 固件，面向软路由、迷你主机与虚拟机部署，系统版本 `r33311-981c978eff`，包管理器为 apk。除品牌标识与预置软件外，网络、防火墙等核心组件保持上游行为。

## 预置软件

**LuCI 与主题**

- 默认简体中文界面，包含 base、firewall、package-manager 等语言包
- Argon 主题，内置 HarmonyOS Sans SC 字体，默认背景与字母 Z 标识为 ZeroWrt 定制资源
- QuickStart 首页概览，默认布局文件为 `/etc/quickstart/home-layout.json`

**网络与代理**

- PassWall 26.12.1，拆分为独立 apk 包，核心组件可按需安装
- OpenClash 0.48.002
- AdGuardHome Lite 1.3.13
- Lucky 3.8.1

**存储与文件**

- DiskMan 0.2.13
- FileTransfer 1-r2
- FUSE3（libfuse3 / fuse3-utils），支持挂载用户态文件系统

**系统工具**

- OpenSSL 命令行工具（openssl-util），便于证书与密钥处理
- WireGuard 内核模块（kmod-wireguard）

**Docker（仅 Docker 版）**

- dockerd、Docker CLI 29.6.1，containerd 2.2.5，runc 1.3.6，docker-compose 5.1.4
- luci-app-dockerman 管理插件
- 数据目录默认 `/opt/docker`，可在 `/etc/config/dockerd` 中修改 `data_root` 与镜像加速地址

## 默认网络

- 多网卡：第一张物理网卡作为 WAN（DHCP），其余网卡桥接为 LAN，管理地址 `http://192.168.100.254`
- 单网卡：该网卡作为 LAN，通过 DHCP 从上游获取地址，并同时作为 IPv6 客户端
- root 默认无密码，建议首次登录后立即设置
- SSH（Dropbear）默认仅监听 LAN 接口，避免管理端口暴露到 WAN
- 首次启动执行 `/etc/uci-defaults/91-x86-auto-network` 识别网卡并生成配置，执行成功后不再覆盖用户修改

## 版本

本仓库提交的是两个版本共用的固件源码：标准版使用默认配置，Docker 版在此基础上额外内置 dockerd 与 luci-app-dockerman。两者除 Docker 组件外内容一致，各自生成 ext4 / squashfs 根文件系统与 BIOS / EFI 引导方式组合的 4 个镜像及 manifest 包清单，构建产物位于 `bin/targets/x86/64/`。

## 构建

构建环境需为 Linux 或 WSL2，源码位于 ext4 等区分大小写的文件系统；推荐 Ubuntu 22.04 及以上，内存不少于 8 GB。

```bash
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig     # 选择 x86/64 目标及所需插件
make -j$(nproc)     # 全量编译
```

- 预装包定义：`target/linux/x86/64/target.mk`
- 默认网络逻辑：`target/linux/x86/base-files/etc/uci-defaults/91-x86-auto-network`
- Docker 版需在 menuconfig 中启用 `docker`、`dockerd`、`luci-app-dockerman`
- 构建产物位于 `bin/targets/x86/64/`

## 升级说明

- 使用 sysupgrade 保留配置升级时，`/etc/os-release` 由 base-files 重新生成为指向 `/usr/lib/os-release` 的符号链接，修复登录页版本号显示为 `null` 的问题
- 跨版本升级前建议备份 `/etc/config`

## 许可

遵循 OpenWrt 上游的 GPL-2.0 许可。

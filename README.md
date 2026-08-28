# 小米路由器 3G (MiWiFi-R3G) 刷入 OpenWrt教程

本项目将指导为R3G刷入OpenWrt，请注意，本项目带有的固件来自网络搜集，可能存在问题或过时，且其可能并非开源软件。

---

## 目录
- [0. 刷机前准备与文件清单](#0-刷机前准备与文件清单)
- [1. 刷入小米原厂开发版固件](#1-刷入小米原厂开发版固件)
- [2. U 盘刷入 miwifi_ssh.bin 开启 SSH](#2-u-盘刷入-miwifi_sshbin-开启-ssh)
- [3. 使用一键工具连接 SSH 并刷入 Breed](#3-使用一键工具连接-ssh-并刷入-breed)
- [4. 进入 Breed 控制台配置并刷入 OpenWrt](#4-进入-breed-控制台配置并刷入-openwrt)


---

## 0. 刷机前准备与文件清单

### 硬件准备
1. **小米路由器 3G 主机及电源适配器**
2. **网线一条**（刷机及恢复控制台建议用网线直连电脑与路由器 LAN 口）
3. **U 盘一个**（容量建议 32GB 以下，必须格式化为 **FAT32** 格式）
4. **细针/取卡针**（用于长按 Reset 重置孔）

---

### 文件清单与下载渠道

| 文件名称 | 作用说明 | 官方/获取渠道                                                           |
| :--- | :--- |:------------------------------------------------------------------------|
| **小米原厂开发版固件** (`miwifi_r3g_all_*.bin`) | 支持通过 U 盘开启 SSH 的官方开发版底包 | [小米路由器官方下载页](http://www1.miwifi.com/miwifi_download.html)     |
| **`miwifi_ssh.bin` 及 root 密码** | 官方 SSH 激活补丁（绑定账号后生成） | [小米开放平台 - 开启 SSH 工具](https://www.miwifi.com/miwifi_open.html) |
| **`breed-mt7621-xiaomi-r3g.bin`** | 小米 R3G 专属 Breed 不死引导程序 | 本地目录已内置                                                          |
| **`openwrt-*-kernel1.bin`** | OpenWrt 独立 Linux 内核映像 | [OpenWrt 官方固件选择器](https://firmware-selector.openwrt.org/)        |
| **`openwrt-*-rootfs0.bin`** | OpenWrt 独立 rootfs 系统文件系统 | [OpenWrt 官方固件选择器](https://firmware-selector.openwrt.org/)        |

#### 1. 小米开发版固件下载页面参考：
访问官网下载页面，选择 **ROM** -> 找到 **小米路由器 3G 开发版** 点击下载。

![小米开发版固件下载](./pic/devfirm.png)

#### 2. 小米 SSH 开启工具获取：
登录小米开放平台，进入 **开启 SSH 工具**。绑定小米账号与路由器后，网页会显示当前路由器的 **root 初始密码**，并提供 `miwifi_ssh.bin` 下载。
> ⚠️ **重要**：请务必记录并保存网页上分配的 **root 密码**！

![开启SSH工具](./pic/ssh.png)

#### 3. OpenWrt 固件下载参考：
在 OpenWrt 固件选择器中搜索 `Xiaomi Mi Router 3G`，分别下载 `KERNEL1` 和 `ROOTFS0` 两个文件。

![OpenWrt固件下载](./pic/opdl.png)

---

## 1. 刷入小米原厂开发版固件

如果你的路由器当前为原厂稳定版，需要先升级至开发版：
1. 电脑连接路由器 Wi-Fi 或 LAN 口，浏览器打开管理后台 `http://192.168.31.1` 并登录。
2. 进入 **常用设置** -> **系统状态** -> **升级检测** -> **手动升级**。
3. 选择下载好的开发版固件（如 `miwifi_r3g_all_2.25.124.bin`），点击开始升级。
4. 等待升级完成，路由器重启。
5. 重新配置路由器上网信息，并使用手机“米家”或“小米WiFi” App 将路由器**绑定到你的小米账号**。

---

## 2. U 盘刷入 miwifi_ssh.bin 开启 SSH

1. 将 U 盘格式化为 **FAT32** 格式（格式化前备份 U 盘内数据）。
2. 将下载到的 `miwifi_ssh.bin` 直接复制到 **U 盘根目录**。
3. **路由器拔掉电源断电**。
4. 将 U 盘插入路由器背部的 USB 接口。
5. 用取卡针按住路由器背后的 **Reset 键不放**，同时**插上电源通电**。
6. 观察前面的指示灯：当指示灯变为**黄色闪烁**时，松开 Reset 键。
7. 等待约 1-2 分钟，路由器完成 SSH 注入后会自动重启，指示灯重新变为**蓝色常亮**。

---

## 3. 使用一键工具连接 SSH 并刷入 Breed

本项目提供了全自动适配老旧 Dropbear 加密算法的批处理工具：[`connect_router.bat`](./connect_router.bat)。

### 步骤 3.1 配置密码
用记事本打开当前目录下的 [`config.ini`](./config.ini)，填入步骤 0 中获取的 root 密码：
```ini
IP=192.168.31.1
PASSWORD=你的root密码
```

### 步骤 3.2 一键上传 Breed
1. 双击运行 [`connect_router.bat`](./connect_router.bat)。
2. 在菜单中输入 `2`（Upload File via SCP）。
3. 提示输入文件路径时，直接将本目录下的 `breed-mt7621-xiaomi-r3g.bin` **拖拽**进窗口，按回车。
4. 远程目标路径直接按回车（默认 `/tmp/`）。
5. 脚本将自动完成免密上传与传输协议兼容。

```text
===================================================
              SCP File Upload
===================================================
 Target: root@192.168.31.1
===================================================

Enter local file path (or drag & drop file here): "C:\Tools_Applications\XiaomiRouter\breed-mt7621-xiaomi-r3g.bin"

Enter remote destination path [Default: /tmp/]: 

Uploading "C:\Tools_Applications\XiaomiRouter\breed-mt7621-xiaomi-r3g.bin" to root@192.168.31.1:/tmp/ ...

===================================================
[OK] File uploaded successfully!
===================================================
```

### 步骤 3.3 刷入 Breed 引导
1. 在主菜单中输入 `1`（Connect SSH Terminal），直接连接路由器终端。
2. 成功登入后，终端会显示 `ARE U OK` 和 OpenWrt 终端提示符。
3. 复制并执行以下刷入命令：
   ```bash
   mtd -r write /tmp/breed-mt7621-xiaomi-r3g.bin Bootloader
   ```
4. 写入完成后系统会自动重启（`-r` 参数即写入完成后立即重启）。

---

## 4. 进入 Breed 控制台配置并刷入 OpenWrt

### 步骤 4.1 进入 Breed Web 恢复控制台
1. 将电脑用网线连接路由器的 **LAN 口**（不要连 WAN 口）。
2. 电脑网卡设置为“自动获取 IP”（DHCP）。
3. **拔掉路由器电源插头**。
4. 用取卡针按住 **Reset 键不放**，同时插上电源。
5. 观察路由器指示灯，当指示灯开始**持续快速闪烁（约 5 秒）**后松开 Reset 键。
6. 电脑打开浏览器，访问 Breed 控制台后台：`http://192.168.1.1`。

---

### 步骤 4.2 清除环境变量（⚠️ 必须执行）
1. 点击左侧导航栏的 **【环境变量编辑】**。
2. 点击清空/删除当前所有环境变量。
3. 点击 **【保存】**。

![环境变量清除](./pic/envdel.png)

---

### 步骤 4.3 选择固件与闪存布局并刷入
1. 点击左侧导航栏的 **【固件更新】** -> 切换到 **【常规固件】** 选项卡。
2. 勾选 **`kernel1`**，点击“选择文件”，选中下载好的 `openwrt-*-kernel1.bin`。
3. 勾选 **`rootfs0`**，点击“选择文件”，选中下载好的 `openwrt-*-rootfs0.bin`。
4. **【闪存布局】下拉菜单中务必选择：`小米 R3G OpenWrt`**。
5. 点击 **【上传】**，并在确认页面点击“更新”。

![闪存布局与固件选择](./pic/selectlayer.png)

6. 等待 Breed 完成内核与 rootfs 的写入，写入完成后路由器会自动重启。
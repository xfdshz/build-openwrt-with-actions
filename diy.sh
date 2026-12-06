#!/bin/bash
# ============================================================
# Redmi AX3000 NSS 固件 - diy.sh
# 放在编译仓库根目录，与 .config 同级，文件名必须是 diy.sh
# 运行时机：克隆基座仓库之后、feeds update 之前
# ============================================================
set -e

# ---------- 1. 默认 LAN 改成 192.168.2.1 ----------
# 你这台现在是 192.168.2.1，主路由是 192.168.1.1，别撞网段
sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate

# ---------- 2. 默认主机名 ----------
sed -i 's/ImmortalWrt/AX3000-NSS/g' package/base-files/files/bin/config_generate || true
sed -i 's/OpenWrt/AX3000-NSS/g' package/base-files/files/bin/config_generate || true

# ---------- 3. 追加第三方 feed ----------
# 注意：用 src-git 前缀，写进 feeds.conf.default（不是 feeds.conf）
echo 'src-git kenzok8small https://github.com/kenzok8/small' >> feeds.conf.default
echo 'src-git kenzok8pkgs  https://github.com/kenzok8/openwrt-packages' >> feeds.conf.default

# ---------- 4. 校验（可选，出问题好看日志）----------
echo "===== feeds.conf.default ====="
cat feeds.conf.default
echo "===== 目标设备确认 ====="
grep -n "redmi-ax3000-ubootmod" target/linux/qualcommax/image/ipq50xx.mk | head -5

# ---------- 5. 设备包不能被清空 ----------
# ubootmod 设备自带 ath11k-firmware-ipq5018-qcn6122 + ipq-wifi-xiaomi_cr8806
# 一旦 CONFIG_TARGET_DEVICE_PACKAGES_* 写成空串，无线固件和校准数据就丢了，WiFi 起不来
echo "===== 设备包检查 ====="
grep -n "ath11k-firmware-ipq5018-qcn6122" target/linux/qualcommax/image/ipq50xx.mk | head -3
grep -n "ipq-wifi-xiaomi_cr8806" target/linux/qualcommax/image/ipq50xx.mk | head -3

# ---------- 6. 无线包名确认 ----------
# 本机是 wpad-openssl（带 802.11k/v/r 和 WPA3），不要退回 wpad-basic-mbedtls
echo "===== wpad 包 ====="
ls package/network/services/hostapd/ 2>/dev/null | head -5

# 结束。不要在这里跑 feeds update 或 make，工作流会做。

#!/bin/sh
set -e
cd /tmp
rm -rf openwrt_auto openwrt_auto.zip
wget https://github.com/patrao2025/openwrt_auto/archive/refs/heads/main.zip -O openwrt_auto.zip
unzip -o openwrt_auto.zip
cd openwrt_auto-main/instalador-novo
chmod +x *.sh
sh instalar-tudo.sh
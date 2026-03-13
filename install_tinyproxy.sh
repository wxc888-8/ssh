#!/bin/bash

# 随机 8 位账号密码
USER=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 8)
PASS=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 8)

PORT=8888
SERVER_IP=$(curl -s ifconfig.me)

# 安装 tinyproxy
sudo apt update -y
sudo apt install tinyproxy -y

# 修改配置
sudo sed -i "s/^Port .*/Port $PORT/" /etc/tinyproxy/tinyproxy.conf
sudo sed -i "s/^Allow /#Allow /" /etc/tinyproxy/tinyproxy.conf

# 添加 BasicAuth
sudo sed -i "/^#BasicAuth /d" /etc/tinyproxy/tinyproxy.conf
echo "BasicAuth $USER $PASS" | sudo tee -a /etc/tinyproxy/tinyproxy.conf

# 允许所有来源（如果没有则添加）
sudo grep -q "Allow 0.0.0.0/0" /etc/tinyproxy/tinyproxy.conf || echo "Allow 0.0.0.0/0" | sudo tee -a /etc/tinyproxy/tinyproxy.conf

# 重启 tinyproxy
sudo systemctl restart tinyproxy
sudo systemctl enable tinyproxy

# 防火墙（GCP 需要你前台设置）
ufw allow $PORT || true

# 输出结果
echo
echo "=============================="
echo "      Tinyproxy 已安装"
echo "=============================="
echo
echo "你的代理："
echo "${SERVER_IP}:${PORT}:${USER}:${PASS}"
echo
echo "保存好这行，用于代理连接"
echo

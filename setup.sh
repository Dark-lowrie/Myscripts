#!/bin/bash

# 检查是否以 root 权限运行
if [ "$EUID" -ne 0 ]; then 
  echo "请使用 root 权限运行此脚本（sudo su）。"
  exit
fi

echo "-----------------------------------"
echo "  Linux SSH 端口及密码修改脚本"
echo "-----------------------------------"

# 1. 修改 SSH 端口
read -p "请输入新的 SSH 端口号 (建议 1024-65535): " NEW_PORT

if [[ $NEW_PORT =~ ^[0-9]+$ ]]; then
    # 备份原始配置文件
    cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
    
    # 使用 sed 修改端口（删除原本的 #Port 22 或 Port XX，添加新端口）
    sed -i "s/^#\?Port.*/Port $NEW_PORT/" /etc/ssh/sshd_config
    
    echo "OK: SSH 端口已设置为 $NEW_PORT"
else
    echo "错误: 输入的端口号无效，跳过端口修改。"
fi

echo "-----------------------------------"

# 2. 修改用户密码
read -p "请输入要修改密码的用户名 (直接回车默认为 root): " USER_NAME
USER_NAME=${USER_NAME:-root}

echo "正在为用户 $USER_NAME 修改密码..."
passwd $USER_NAME

echo "-----------------------------------"

# 3. 重启 SSH 服务
echo "正在重启 SSH 服务以应用更改..."
systemctl restart sshd

if [ $? -eq 0 ]; then
    echo "完成！"
    echo "请记录：新的 SSH 端口为 $NEW_PORT，请使用新密码登录。"
    echo "注意：在断开当前连接前，请务必开一个新终端测试是否能成功登录！"
else
    echo "重启 SSH 服务失败，请检查配置文件。"
fi

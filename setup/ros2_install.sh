#!/bin/bash
# ROS2 Humble + Nav2 + TurtleBot3 安装脚本 v2（修复过期签名密钥，改用官方 ros2-apt-source + TUNA 镜像）
set -e

echo "=== [1/5] 移除旧 ROS2 源配置 ==="
sudo rm -f /etc/apt/sources.list.d/ros2.list

echo "=== [2/5] 安装官方 ros2-apt-source（自带 2023 后新签名密钥）==="
if [ ! -s /tmp/ros2-apt-source_1.3.0.jammy_all.deb ]; then
  curl -sL --max-time 120 -o /tmp/ros2-apt-source_1.3.0.jammy_all.deb \
    "https://github.com/ros-infrastructure/ros-apt-source/releases/download/1.3.0/ros2-apt-source_1.3.0.jammy_all.deb"
fi
sudo dpkg -i /tmp/ros2-apt-source_1.3.0.jammy_all.deb

echo "=== [3/5] 配置源：清华镜像 + 仅amd64 + 去掉deb-src ==="
sudo sed -i 's|http://packages.ros.org/ros2/ubuntu|https://mirrors.tuna.tsinghua.edu.cn/ros2/ubuntu|' /etc/apt/sources.list.d/ros2.sources
sudo sed -i 's|^Types: deb deb-src$|Types: deb|' /etc/apt/sources.list.d/ros2.sources
grep -q '^Architectures:' /etc/apt/sources.list.d/ros2.sources || \
  sudo sed -i 's|^Types: deb$|Types: deb\nArchitectures: amd64|' /etc/apt/sources.list.d/ros2.sources
grep -h "Types\|Architectures\|URIs" /etc/apt/sources.list.d/ros2.sources

echo "=== [4/5] apt update + 安装 ROS2 Humble / Nav2 / TurtleBot3 / Gazebo / colcon（约2-4GB）==="
sudo apt update
sudo DEBIAN_FRONTEND=noninteractive apt install -y \
  ros-humble-desktop \
  ros-humble-navigation2 \
  ros-humble-nav2-bringup \
  ros-humble-turtlebot3 \
  ros-humble-turtlebot3-gazebo \
  ros-humble-gazebo-ros-pkgs \
  python3-colcon-common-extensions

echo "=== [5/5] 验证 ==="
ls /opt/ros/
if [ -d /opt/ros/humble ]; then
  echo "=== ✅ ROS2 Humble 安装成功 ==="
else
  echo "=== ❌ 安装未完成，请把上方错误信息发给助手 ==="
  exit 1
fi

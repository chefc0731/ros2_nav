#!/bin/bash
# 一键退出导航 demo：优雅停 Nav2 → 停仿真 → 清 RViz，保证无残留
echo "[1/3] 停止 Nav2..."
pkill -INT -f "navigation2.launc[h]" 2>/dev/null
sleep 3
pkill -9 -f "navigation2.launc[h]" 2>/dev/null
pkill -9 -f "component_containe[r]_isolated" 2>/dev/null

echo "[2/3] 停止仿真 (Gazebo)..."
pkill -INT -f "gzserve[r]" 2>/dev/null
sleep 3
pkill -9 -f "gzserve[r]" 2>/dev/null
pkill -9 -f "gzclien[t]" 2>/dev/null
pkill -9 -f "turtlebot3_world.launc[h]" 2>/dev/null

echo "[3/3] 停止 RViz..."
pkill -9 -f "rviz[2] " 2>/dev/null
sleep 2

echo "=== 自检（应全部为空）==="
pgrep -af "gzserve[r]|gzclien[t]|rviz[2] |navigation2.launc[h]|component_containe[r]" | grep -v pgrep || echo "已全部退出，无残留"
ss -tlnp 2>/dev/null | grep 11346 || echo "端口 11346 已释放"

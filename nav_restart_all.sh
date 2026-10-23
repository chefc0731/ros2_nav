#!/bin/bash
# 一键重启官方 TB3+Nav2 导航 demo（先清理，再从零拉起）
# 注意：必须先发初始位姿再等 Nav2 active——global_costmap 激活依赖 map→odom，
#       而 AMCL 只有收到 /initialpose 才会发布它，否则 Nav2 激活会一直卡住。
# 用法: bash ~/nav_demo/nav_restart_all.sh
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "[1/5] 清理旧进程..."
pkill -9 -f "navigation2.launc[h]" 2>/dev/null
pkill -9 -f "component_containe[r]_isolated" 2>/dev/null
pkill -9 -f "turtlebot3_world.launc[h]" 2>/dev/null
pkill -9 -f "gzserve[r]" 2>/dev/null
pkill -9 -f "gzclien[t]" 2>/dev/null
pkill -9 -f "rviz[2]" 2>/dev/null
sleep 2

echo "[2/5] 启动仿真 (turtlebot3_world)..."
setsid nohup bash "$DIR/nav_official_gazebo.sh" </dev/null >/tmp/nav_sim.log 2>&1 &
SIM_OK=0
for i in $(seq 1 30); do
  sleep 2
  if env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export ROS_DOMAIN_ID=42 && timeout 3 ros2 topic list 2>/dev/null | grep -q "^/scan$"'; then
    SIM_OK=1; echo "    仿真就绪 (${i}x2s)"; break
  fi
done
if [ "$SIM_OK" -ne 1 ]; then echo "    仿真未就绪，查看 /tmp/nav_sim.log"; exit 1; fi

echo "[3/5] 启动 Nav2，并先发初始位姿（解锁全局 costmap 激活）..."
setsid nohup bash "$DIR/nav_official_nav2.sh" </dev/null >/tmp/nav_nav2.log 2>&1 &
POSE_OK=0
for i in $(seq 1 8); do
  sleep 3
  bash "$DIR/nav_official_init.sh" >/dev/null 2>&1
  POSE=$(env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export ROS_DOMAIN_ID=42 && timeout 6 ros2 topic echo /amcl_pose --once 2>/dev/null' | head -1)
  if [ -n "$POSE" ]; then POSE_OK=1; echo "    初始位姿已生效 (第${i}次)"; break; fi
  echo "    等待 AMCL 就绪，重发初始位姿 (${i}/8)..."
done
if [ "$POSE_OK" -ne 1 ]; then
  echo "    警告：未收到 /amcl_pose，继续等待 Nav2（查看 /tmp/nav_nav2.log）"
fi

echo "    等待 Nav2 全节点 active..."
NAV_OK=0
for i in $(seq 1 20); do
  states=$(env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export ROS_DOMAIN_ID=42 && for n in amcl bt_navigator controller_server planner_server; do timeout 8 ros2 lifecycle get /$n 2>/dev/null; done' 2>/dev/null | grep -c "^active ")
  if [ "$states" -ge 4 ]; then NAV_OK=1; echo "    Nav2 就绪 (${states}/4, ${i}x3s)"; break; fi
  echo "    已等待 $((i*3))s，active ${states}/4"
  sleep 3
done
if [ "$NAV_OK" -ne 1 ]; then
  echo "    警告：Nav2 未全部 active，请查看 /tmp/nav_nav2.log；仍继续重启 RViz"
fi

echo "[4/5] 等 5s 后重启 RViz（use_sim_time=true，本地配置）..."
sleep 5
pkill -9 -f "rviz[2]" 2>/dev/null; sleep 2
export RVIZ_CFG="$DIR/rviz/tb3_navigation2.rviz"
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export TURTLEBOT3_MODEL=waffle DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority ROS_DOMAIN_ID=42 OMP_NUM_THREADS=4 MKL_NUM_THREADS=4 && setsid nohup rviz2 -d "$RVIZ_CFG" --ros-args -p use_sim_time:=true </dev/null >/tmp/nav_rviz.log 2>&1 &'
sleep 12

echo "[5/5] 自检与排窗口..."
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export ROS_DOMAIN_ID=42 && timeout 8 ros2 topic echo /amcl_pose --once 2>/dev/null | grep -A2 "position:" | head -3'
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export ROS_DOMAIN_ID=42 && for n in amcl bt_navigator controller_server planner_server; do echo -n "/$n: "; timeout 8 ros2 lifecycle get /$n 2>/dev/null; done'

export DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority; sleep 3
GZID=$(xwininfo -root -tree 2>/dev/null | grep '"Gazebo"' | grep -oE "^ *0x[0-9a-f]+" | head -1 | tr -d ' ')
RVID=$(xwininfo -root -tree 2>/dev/null | grep "RViz" | grep -oE "^ *0x[0-9a-f]+" | head -1 | tr -d ' ')
[ -n "$GZID" ] && python3 "$DIR/xwin_ctl.py" $GZID 10 150 1484 1150 2>/dev/null
sleep 1
[ -n "$RVID" ] && python3 "$DIR/xwin_ctl.py" $RVID 1290 150 1250 1150 2>/dev/null
echo ""
echo "完成！Gazebo(左) + RViz(右) 已就绪，机器人定位在 (-2, -0.5)，可以点目标了。"
echo "误点 2D Pose Estimate 后自救（机器人在出生点时）: bash ~/nav_demo/nav_official_init.sh"
echo "RViz 显示空白/无小车自救: bash ~/nav_demo/nav_fix_rviz.sh"

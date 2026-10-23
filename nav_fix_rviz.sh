#!/bin/bash
# RViz 显示空白/无小车/无感知 一键修复（Nav2 健康时单独重启 RViz 即可）
# 根因：1) RViz 若在 TF 就绪前启动、或不带 use_sim_time，变换缓存对不上；
#       2) 官方配置里 RobotModel 默认关闭，且 /robot_description 是 transient local QoS
# 本地配置 ~/nav_demo/rviz/tb3_navigation2.rviz 已打开 RobotModel 并改为 Transient Local
# 用法: bash ~/nav_demo/nav_fix_rviz.sh
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export RVIZ_CFG="$DIR/rviz/tb3_navigation2.rviz"
pkill -f "rviz[2] "
sleep 3
setsid env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c 'source /opt/ros/humble/setup.bash && export TURTLEBOT3_MODEL=waffle DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority ROS_DOMAIN_ID=42 OMP_NUM_THREADS=4 MKL_NUM_THREADS=4 && exec setsid rviz2 -d "$RVIZ_CFG" --ros-args -p use_sim_time:=true </dev/null >/tmp/nav_rviz.log 2>&1' >/dev/null 2>&1 < /dev/null &
sleep 15
pgrep -f "rviz[2] " >/dev/null && echo "RViz 已重启（use_sim_time=true），几秒后画面恢复" || echo "启动失败，查看 /tmp/nav_rviz.log"
sleep 5
export DISPLAY=:0 XAUTHORITY=/run/user/1000/gdm/Xauthority
RVID=$(xwininfo -root -tree 2>/dev/null | grep "RViz" | grep -oE "^ *0x[0-9a-f]+" | head -1 | tr -d ' ')
[ -n "$RVID" ] && python3 "$DIR/xwin_ctl.py" $RVID 1290 150 1250 1150

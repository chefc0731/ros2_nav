#!/bin/bash
# 官方 Nav2 导航（终端2）：AMCL + NavFn + DWB（官方 waffle.yaml 参数，自动起 RViz）
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c '
source /opt/ros/humble/setup.bash
export TURTLEBOT3_MODEL=waffle
export DISPLAY=:0
export XAUTHORITY=/run/user/1000/gdm/Xauthority
export ROS_DOMAIN_ID=42
export OMP_NUM_THREADS=4
export MKL_NUM_THREADS=4
ros2 launch turtlebot3_navigation2 navigation2.launch.py use_sim_time:=True
'

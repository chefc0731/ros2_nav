#!/bin/bash
# 官方 TB3 仿真（终端1）：turtlebot3_world + waffle
# 端口 11346 与老 ROS1 工程隔离；domain 42 隔离 DDS
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c '
source /opt/ros/humble/setup.bash
source /usr/share/gazebo/setup.sh
export TURTLEBOT3_MODEL=waffle
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models
export DISPLAY=:0
export XAUTHORITY=/run/user/1000/gdm/Xauthority
export GAZEBO_MASTER_URI=http://localhost:11346
export ROS_DOMAIN_ID=42
export OMP_NUM_THREADS=4
export MKL_NUM_THREADS=4
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py
'

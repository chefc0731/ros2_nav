#!/bin/bash
# 启动 DRL-VO GUI 演示（Gazebo 窗口 + RViz 窗口）
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH \
    -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH \
    -u LD_LIBRARY_PATH -u PYTHONPATH bash -c '
source /opt/ros/humble/setup.bash
source /usr/share/gazebo/setup.sh 2>/dev/null
cd ~/nav2_ws
source install/setup.bash
export TURTLEBOT3_MODEL=waffle
export GAZEBO_MODEL_PATH="$GAZEBO_MODEL_PATH:/opt/ros/humble/share/turtlebot3_gazebo/models"
export DISPLAY=:0
export GAZEBO_MASTER_URI=http://localhost:11346
export ROS_DOMAIN_ID=42
export OMP_NUM_THREADS=4
export MKL_NUM_THREADS=4
ros2 launch nav2_bringup tb3_simulation_launch.py headless:=False \
  world:=/opt/ros/humble/share/turtlebot3_gazebo/worlds/turtlebot3_world.world \
  params_file:=/home/user/nav2_ws/src/drl_vo_nav/nav2py_drl_vo/tb3_drl_vo_nav2_params.yaml
'

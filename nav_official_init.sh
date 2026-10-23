#!/bin/bash
# 发初始位姿 (-2.0, -0.5, 朝向0)，等 AMCL 收敛
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c '
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=42
ros2 topic pub -1 /initialpose geometry_msgs/msg/PoseWithCovarianceStamped "{header: {frame_id: map}, pose: {pose: {position: {x: -2.0, y: -0.5, z: 0.0}, orientation: {w: 1.0}}}}" 
'

#!/bin/bash
# 设置 AMCL 初始位姿（机器人出生点）
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=42
ros2 topic pub -1 /initialpose geometry_msgs/msg/PoseWithCovarianceStamped \
  "{header: {frame_id: 'map'}, pose: {pose: {position: {x: -2.0, y: -0.5}, orientation: {z: 0.0, w: 1.0}}}}" >/dev/null 2>&1
echo "初始位姿已设置 (-2.0, -0.5)"

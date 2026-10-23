#!/bin/bash
# 目标1: (0.0, 0.5) 穿越中心柱群（已验证可成功）
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=42
ros2 action send_goal /navigate_to_pose nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: 'map'}, pose: {position: {x: 0.0, y: 0.5}, orientation: {z: 0.0, w: 1.0}}}}"

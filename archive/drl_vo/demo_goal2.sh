#!/bin/bash
# 目标2: (-1.5, -0.5) 返回左侧（注意：策略有切柱角风险，卡住属正常现象）
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=42
ros2 action send_goal /navigate_to_pose nav2_msgs/action/NavigateToPose \
  "{pose: {header: {frame_id: 'map'}, pose: {position: {x: -1.5, y: -0.5}, orientation: {z: 0.0, w: 1.0}}}}"

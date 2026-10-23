#!/bin/bash
# 用法: ./nav_official_goal.sh x y   （发 NavigateToPose 并等待结果）
X=${1:-0.0}; Y=${2:-0.5}
env -u ROS_DISTRO -u ROS_VERSION -u ROS_PYTHON_VERSION -u ROS_PACKAGE_PATH -u ROS_ETC_DIR -u ROS_ROOT -u AMENT_PREFIX_PATH -u CMAKE_PREFIX_PATH -u LD_LIBRARY_PATH -u PYTHONPATH bash -c "
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=42
ros2 action send_goal --wait-for-status /navigate_to_pose nav2_msgs/action/NavigateToPose \"{pose: {header: {frame_id: map}, pose: {position: {x: $X, y: $Y, z: 0.0}, orientation: {w: 1.0}}}}\"
"

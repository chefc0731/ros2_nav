#!/usr/bin/env python3
import sys
import rclpy
from rclpy.node import Node
from rclpy.action import ActionClient
from nav2_msgs.action import NavigateToPose
from geometry_msgs.msg import PoseStamped

def main():
    x, y = float(sys.argv[1]), float(sys.argv[2])
    timeout_s = float(sys.argv[3]) if len(sys.argv) > 3 else 150.0
    rclpy.init()
    node = Node("goal_sender")
    client = ActionClient(node, NavigateToPose, "/navigate_to_pose")
    if not client.wait_for_server(timeout_sec=30.0):
        print("RESULT: NO_SERVER")
        return
    goal = NavigateToPose.Goal()
    pose = PoseStamped()
    pose.header.frame_id = "map"
    pose.pose.position.x, pose.pose.position.y = x, y
    pose.pose.orientation.w = 1.0
    goal.pose = pose
    import time
    t0 = time.time()
    future = client.send_goal_async(goal)
    rclpy.spin_until_future_complete(node, future, timeout_sec=10.0)
    handle = future.result()
    if handle is None:
        print("RESULT: REJECTED")
        return
    res_fut = handle.get_result_async()
    rclpy.spin_until_future_complete(node, res_fut, timeout_sec=timeout_s)
    if res_fut.done():
        status = handle.status
        # 4=SUCCEEDED, 5=CANCELED, 6=ABORTED
        print(f"RESULT: status={status} elapsed={time.time()-t0:.1f}s "
              f"({'SUCCEEDED' if status==4 else 'CANCELED' if status==5 else 'ABORTED' if status==6 else status})")
    else:
        handle.cancel_goal()
        print(f"RESULT: TIMEOUT after {timeout_s}s")
    node.destroy_node()
    rclpy.shutdown()

if __name__ == "__main__":
    main()

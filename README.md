# TurtleBot3 + Nav2 官方导航 Demo

纯官方组件的可复现基线：TurtleBot3 waffle + turtlebot3_world + 官方 `waffle.yaml`。
当前配置为 AMCL + NavFn + DWB，零自研组件、零参数改动。

## 环境

- ROS2 Humble + Gazebo 11 + `turtlebot3_gazebo` / `turtlebot3_navigation2`（apt 官方包）
- 固定隔离：`ROS_DOMAIN_ID=42`，`GAZEBO_MASTER_URI=http://localhost:11346`
- 各脚本自带环境清理和变量设置，使用前不需要手动 source

## 常用命令

| 操作 | 命令 |
|---|---|
| 一键启动（仿真 + Nav2 + RViz + 初始位姿 + 排窗口） | `bash ~/nav_demo/nav_restart_all.sh` |
| 发导航目标（推荐，自动等待结果） | `python3 ~/nav_demo/nav_goal_wait.py 0.0 0.5` |
| 一键全部退出 | `bash ~/nav_demo/nav_stop_all.sh` |
| 误点 2D Pose Estimate 自救（车在出生点时） | `bash ~/nav_demo/nav_official_init.sh` |
| RViz 空白 / 无小车 / 无感知 | `bash ~/nav_demo/nav_fix_rviz.sh` |

启动后等待脚本输出“完成！Gazebo(左) + RViz(右) 已就绪”，约 40 秒（冷启动可能更久）。
看到机器人定位在 `(-2, -0.5)` 后再发目标。发目标可加超时参数，单位秒：
`python3 ~/nav_demo/nav_goal_wait.py 0.0 0.5 150`。

已验证目标点：`(0.0, 0.5)`、`(1.5, 0.5)`、`(-1.5, -0.5)`、`(-2.0, -0.5)`。
柱环中心 `(0, 0)` 不建议作为演示目标（低速穿行会触发恢复行为）。
结果码：4=SUCCEEDED，5=CANCELED，6=ABORTED。

## 工具链（三层）

- 感知层：LDS-01 激光雷达 `/scan` + `/odom` → AMCL 粒子滤波定位（维护 `map→odom`）；
  costmap = StaticLayer（先验地图）+ ObstacleLayer/VoxelLayer（实时障碍）+
  InflationLayer。关键参数：分辨率 0.05 m/px，车体半径 0.15 m，膨胀半径 0.5 m。
- 规划层：`bt_navigator` 行为树调度（重规划 + 自愈恢复）；`NavFn`
  （`nav2_navfn_planner::NavfnPlanner`）在全局 costmap 上做图搜索，输出全局路径。
- 控制层：`DWB`（`dwb_core::DWBLocalPlanner`）采样局部速度并打分择优，
  `max_vel_x=0.3 m/s`；SimpleGoalChecker 容差 0.25 m；velocity_smoother 平滑后
  发 `/cmd_vel` 给差速驱动。

诚实边界：全链路没有学习组件，是经典基线。DRL-VO 的 ROS2 版本只替换了控制层的
FollowPath 插件，感知层和规划层与本 demo 相同。

## 注意

- 不要点 RViz 的 `2D Pose Estimate`：它会发布 `/initialpose`，把定位传送到点击处，
  造成地图与感知错位。误点后若车仍在出生点，执行 `nav_official_init.sh` 即可。
- 退出请用 `nav_stop_all.sh`，不建议直接叉窗口（可能留下 gzserver / RViz 进程）。
- 启动时不要提前 Ctrl+C：第 3 步要先让 AMCL 收到初始位姿，全局 costmap 才能完成激活；
  正常会输出“Nav2 就绪 (4/4)”。
- RViz 使用本地配置 `~/nav_demo/rviz/tb3_navigation2.rviz`：官方配置默认关闭 RobotModel，
  且 `/robot_description` 是 transient local QoS，订阅端默认 volatile 收不到；本地配置已
  打开车体显示并把 QoS 改为 Transient Local，同时去掉 Humble 中不存在的 Selector/Docking 面板。
- 详细排障记录见 `~/桌面/AGENTS.md` 第六.4 节。

## 目录说明

- `nav_restart_all.sh` / `nav_stop_all.sh` / `nav_fix_rviz.sh`：日常一键操作
- `nav_official_gazebo.sh` / `nav_official_nav2.sh` / `nav_official_init.sh`：分步启动
- `nav_goal_wait.py`：rclpy 发 NavigateToPose 并同步等待结果
- `xwin_ctl.py`：无 wmctrl/xdotool 环境下的 X11 窗口排布工具
- `rviz/tb3_navigation2.rviz`：基于官方配置的本地 RViz 配置（显示车体、清理面板）
- `archive/drl_vo/`：DRL-VO 时期的旧 demo 脚本（已不再使用）
- `archive/nav_official_goal.sh`：Humble 不支持 `--wait-for-status` 的旧版发目标脚本
- `archive/output.mp4`：误录的 10 秒终端画面，不是演示录像
- `setup/ros2_install.sh`：ROS2 / Nav2 / TurtleBot3 环境安装（一次性）
- DRL-VO 工作区仍在 `~/nav2_ws`，因 colcon 构建产物含绝对路径，未搬动

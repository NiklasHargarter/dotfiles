# Sourced by zshrc on every machine; only does something on robotics
# workstations, i.e. where ROS 2 is installed (apt in /opt/ros, or RoboStack
# via pixi in ~/ros-lyrical). Everywhere else it returns immediately.
[[ -d /opt/ros || -d ~/ros-lyrical ]] || return 0

# pixi: conda-based package manager, used here only for RoboStack ROS 2.
[[ -d ~/.pixi/bin ]] && path=(~/.pixi/bin $path)

# rosenv: load the apt-installed ROS 2 distro (newest one in /opt/ros).
# Not automatic, so a plain shell stays free of ROS env vars.
rosenv() {
  local distros=(/opt/ros/*(N/))
  (( $#distros )) || { echo "no ROS 2 in /opt/ros" >&2; return 1; }
  source $distros[-1]/setup.zsh
  export FASTDDS_BUILTIN_TRANSPORTS=UDPv4
  echo "ROS 2 ${distros[-1]:t}"
}

# base-rviz: RViz (ROS 2 Lyrical from ~/ros-lyrical) for the create-base robot:
# SLAM map, scan, Nav2 panel and goal tools. Works from any directory.
base-rviz() {
  pixi run --manifest-path ~/ros-lyrical/pixi.toml rviz2 \
    -d ~/robotics/create-base/create_base/rviz/nav.rviz \
    --ros-args -r __ns:=/base -r /tf:=/base/tf -r /tf_static:=/base/tf_static "$@"
}

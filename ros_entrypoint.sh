#!/bin/bash
set -e

# Source ROS 2 system workspace
if [ -f "/opt/ros/jazzy/setup.bash" ]; then
    source "/opt/ros/jazzy/setup.bash"
fi

# Source local workspace
if [ -f "/home/ubuntu/ros2_ws/install/setup.bash" ]; then
    source "/home/ubuntu/ros2_ws/install/setup.bash"
fi

exec "$@"

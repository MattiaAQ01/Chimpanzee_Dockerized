#!/bin/bash
set -e

# Carica l'ambiente di base di ROS 2
source /opt/ros/jazzy/setup.bash

# Carica l'ambiente del nostro workspace (se è stato compilato)
if [ -f "/ros2_ws/install/setup.bash" ]; then
    source /ros2_ws/install/setup.bash
fi

# Esegue il comando passato dall'utente (es. ros2 launch...)
exec "$@"
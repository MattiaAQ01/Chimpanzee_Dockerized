FROM tiryoh/ros2-desktop-vnc:jazzy

# Set environment
ENV ROS_DISTRO=jazzy
ENV WORKSPACE=/home/ubuntu/ros2_ws

# Switch to root to install dependencies
USER root

# Install system dependencies if any (e.g. build tools)
RUN apt-get update && apt-get install -y \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-pip \
    wget \
    ros-jazzy-rqt-image-view \
    ros-jazzy-rqt-common-plugins \
    && rm -rf /var/lib/apt/lists/*

# Fix python dependencies
# numpy<2 is required for cv_bridge compatibility in Jazzy/Noble
# ultralytics is required for vision_node
RUN pip3 install --break-system-packages "numpy<2" ultralytics

# Download YOLO model to /opt/models
RUN mkdir -p /opt/models && \
    wget https://github.com/ultralytics/assets/releases/download/v0.0.0/yolov8n.pt -O /opt/models/yolov8n.pt && \
    chmod 644 /opt/models/yolov8n.pt

# Create workspace directory
WORKDIR ${WORKSPACE}

# Copy the source code
# Assuming the build context is the root of the repo (where 'src' is)
COPY src ${WORKSPACE}/src

# Install ROS dependencies
RUN apt-get update && \
    rosdep update && \
    rosdep install --from-paths src --ignore-src -r -y && \
    rm -rf /var/lib/apt/lists/*

# Build the workspace
# Using bash to ensure environment is sourced if needed, though colcon usually handles it.
# We explicitly source ros base just in case.
RUN /bin/bash -c "source /opt/ros/jazzy/setup.bash && colcon build --symlink-install"

# Copy entrypoint script
COPY ros_entrypoint.sh /ros_entrypoint.sh
RUN chmod +x /ros_entrypoint.sh

# Copy supervisord config for simulation auto-start
COPY glvis_sim.conf /etc/supervisor/conf.d/glvis_sim.conf

# Fix permissions for the ubuntu user
RUN chown -R ubuntu:ubuntu ${WORKSPACE}

# Switch back to non-root user for runtime if desired, 
# although tiryoh image often runs supervisord as root or handles user switch.
# The base image expects CMD ["/usr/bin/supervisord"] which runs as root usually 
# but spawns VNC as 'ubuntu'.

# Default command: Inherit from base image (usually supervisord with config)
# CMD ["/usr/bin/supervisord"]
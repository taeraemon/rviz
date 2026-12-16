#!/usr/bin/env bash
# Faster point cloud rendering for RViz on ROS 2 Humble.
#
# Builds rviz_rendering and rviz_default_plugins from the humble-fast branch of
# github.com/taeraemon/rviz (the point cloud speedups merged upstream in rviz 17,
# ros2/rviz #1901-#1906, ported to Humble) into an overlay workspace, and sources it
# from ~/.bashrc. The rest of RViz stays the apt one.
#
#   curl -fsSL https://raw.githubusercontent.com/taeraemon/rviz/humble-fast/install_humble_fast.sh | bash
#
# Update: run it again. Undo: delete the "rviz humble-fast" line from ~/.bashrc
# (and the workspace, ~/rviz_fast_ws by default).
# For huge accumulated clouds, set "Max Points Per Pixel" (e.g. 1) on the PointCloud2 display.
set -e
WS=${RVIZ_FAST_WS:-$HOME/rviz_fast_ws}
REPO=${RVIZ_FAST_REPO:-https://github.com/taeraemon/rviz.git}

source /opt/ros/humble/setup.bash
if [ -d "$WS/src/rviz/.git" ]; then
  git -C "$WS/src/rviz" pull --ff-only
else
  mkdir -p "$WS/src"
  git clone --depth 1 -b humble-fast "$REPO" "$WS/src/rviz"
fi
cd "$WS"
colcon build --packages-select rviz_rendering rviz_default_plugins \
  --packages-ignore rviz_rendering_tests rviz_visual_testing_framework \
  --cmake-args -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF

LINE="source $WS/install/setup.bash  # rviz humble-fast"
grep -qxF "$LINE" ~/.bashrc || echo "$LINE" >> ~/.bashrc
echo "Done. Open a new terminal and run rviz2."

# Insight Viewer for Linux

Insight Viewer is a real-time viewer for Insight cameras. It shows the RGB,
stereo and depth streams, a 3D point cloud, IMU plots and the VIO trajectory,
and lets you change stream formats and camera parameters.

## Requirements

- Linux aarch64 with glibc 2.34 or later (Ubuntu 22.04 or later)
- A graphics driver with OpenGL 2.1 or later
- An X11 desktop session (or XWayland)

## Quick start

1. Install the system libraries and the device permission rule (needs sudo):

   ```bash
   ./install_deps.sh
   ```

   Re-plug the device afterwards so the new permissions apply.

2. Start the viewer:

   ```bash
   ./run.sh
   ```

   To use a different configuration file:

   ```bash
   ./run.sh path/to/config.json
   ```

The device can be plugged in before or after the viewer starts. It is also
detected when it is unplugged, re-plugged or replaced with another model.

## Package contents

```text
Insight-Viewer-Linux/
├── bin/
│   └── InsightViewer      # Main program
├── lib/                   # Bundled libraries (Insight SDK, libjpeg-turbo)
├── configs/
│   └── default.json       # Default configuration
├── run.sh                 # Launcher (always use this to start the viewer)
├── install_deps.sh        # Installs system libraries and the udev rule
└── README.md
```

The viewer writes the following next to `run.sh`:

- `settings.json`: camera settings saved from the UI
- `imgui.ini`: window layout
- `saved_images/`: images and test info saved from Tools > Settings

## Configuration

Edit `configs/default.json` to change the default application settings.
Stream formats, resolutions and frame rates are read from the device at
startup and can be changed in the Camera Settings window.

## Troubleshooting

**"GLIBC_x.y not found" when starting**

This package was built for a newer system than the one you are running.
Use a system that meets the glibc requirement above, or build the viewer
from source on your system.

**The viewer reports missing libraries**

Run `./install_deps.sh`. On distributions other than Debian/Ubuntu, install
SDL2, OpenGL (`libOpenGL.so.0`) and GLU (`libGLU.so.1`) with your package
manager.

**No video or IMU data, or "permission denied" in the log**

The udev rule is missing or the device was not re-plugged after installing
it. Run `./install_deps.sh`, then unplug and re-plug the device. As a
temporary workaround you can start the viewer with `sudo ./run.sh`.

**The window does not open**

Make sure a desktop session is running and `DISPLAY` is set, for example:

```bash
export DISPLAY=:0
./run.sh
```

**Rendering is very slow**

The system may be using software OpenGL. Check that a hardware graphics
driver is installed (`glxinfo -B` should not report "llvmpipe").

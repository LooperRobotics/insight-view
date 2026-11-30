# Insight Viewer for macOS

Insight Viewer is a real-time viewer for Insight cameras. It shows the RGB,
stereo and depth streams, a 3D point cloud, IMU plots and the VIO trajectory,
and lets you change stream formats and camera parameters.

## Requirements

- A Mac with Apple Silicon (M1 or later). Intel Macs are not supported.
- macOS 11 (Big Sur) or later

No extra libraries need to be installed. SDL, libusb and libjpeg-turbo are
bundled inside the app.

## Quick start

1. Open Terminal and go to this folder:

   ```bash
   cd path/to/Insight-Viewer-Mac
   ```

2. Start the viewer:

   ```bash
   ./run.sh
   ```

   To use a different configuration file:

   ```bash
   ./run.sh path/to/config.json
   ```

On the first run, `run.sh` removes the download quarantine flag from the app
and re-signs it locally if needed, so macOS does not block it. It may ask for
your password for this step.

The device can be plugged in before or after the viewer starts. It is also
detected when it is unplugged, re-plugged or replaced with another model.

## Package contents

```text
Insight-Viewer-Mac/
├── InsightViewer.app/     # Application bundle (program and bundled libraries)
├── configs/
│   └── default.json       # Default configuration
├── run.sh                 # Launcher (always use this to start the viewer)
└── README.md
```

The viewer writes the following next to `run.sh`:

- `settings.json`: camera settings saved from the UI
- `imgui.ini`: window layout
- `saved_images/`: images and test info saved from Tools > Settings

Start the viewer with `run.sh` rather than by double-clicking
`InsightViewer.app`. When it is started by double-click, it does not use
`configs/default.json` from this folder and may not be able to save settings
or images.

## Configuration

Edit `configs/default.json` to change the default application settings.
Stream formats, resolutions and frame rates are read from the device at
startup and can be changed in the Camera Settings window.

## Troubleshooting

**"permission denied" when running `./run.sh`**

The execute permission was lost when the package was copied or extracted.
Run it with `bash run.sh` instead, or restore the permission:

```bash
chmod +x run.sh
./run.sh
```

**"Apple Silicon" or "macOS 11.0" error when starting**

The Mac does not meet the requirements above. This build only runs on
Apple Silicon Macs with macOS 11 or later.

**"InsightViewer is damaged" or "cannot verify the developer"**

The app was opened directly instead of through `run.sh`. Start it with
`./run.sh`, which clears the quarantine flag. To do it by hand:

```bash
xattr -dr com.apple.quarantine InsightViewer.app
codesign --force --deep --sign - InsightViewer.app
```

**"Missing bundled libraries" error**

The package is incomplete. Download the full Insight-Viewer-Mac package
again and extract it without modifying `InsightViewer.app`.

**No video or IMU data**

Unplug and re-plug the device, preferably directly into the Mac rather than
through a hub. Close any other application that may be using the camera.
If macOS asks whether Terminal may access the camera or USB accessories,
allow it. As a temporary workaround you can start the viewer with
`sudo ./run.sh`.

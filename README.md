# Tactical Ops: Assault on Terror for Linux

Run **Tactical Ops: Assault on Terror (v3.4.0 / v3.5.0)** natively on Linux using the OldUnreal 469e-based Fixed Pack.

## Tested on

- Ubuntu 22.04 LTS
- Fedora Linux 43
- Arch Linux (Hyprland / Wayland)

## About

**Updated to 469e**

This installation script is based on `TO-Fixed-Pack-v469e.zip` and `TOFP469e-Linux-amd64.zip`.

It automates the patch installation for Tactical Ops versions **3.4.0 and 3.5.0**.

Original files are available at [tactical-ops.eu](https://tactical-ops.eu/to-aot-fixed-pack.php).

---

## Installation

Make the installation script executable and run it:

```bash
chmod +x install.sh
./install.sh
```

The installer detects your architecture, lets you choose the install location, and creates
**Tactical Ops 3.4** and **Tactical Ops 3.5** shortcuts in your app menu and on your desktop.

To uninstall, run `./install.sh` again and choose **Uninstall**.

### Run the game

Launch **Tactical Ops 3.4** or **Tactical Ops 3.5** from your app menu, or navigate to the game's `System` directory:

```bash
cd TacticalOps/TO3X0/System/
chmod +x TacticalOps.sh
./TacticalOps.sh
```

Replace `TO3X0` with your installed version directory, such as `TO340` or `TO350`.

---

## Troubleshooting

### 1. Audio crash on Arch Linux

**Symptoms:**

The game crashes during startup with the following error:

```text
free(): invalid size
Signal: SIGIOT [iot trap]
ALAudio.so
```

This issue was reproduced on Arch Linux with glibc 2.44 and Hyprland (Wayland).

The crash appears to involve a C++ library compatibility issue during `ALAudio.so` initialization.

**Solution (tested on Arch Linux):**

Preload the system's `libstdc++.so.6` before launching the game.

```bash
cd TacticalOps/TO350/System/
LD_PRELOAD=/usr/lib/libstdc++.so.6 ./TacticalOps.sh
```

This resolved the audio initialization crash and restored working audio on the tested Arch Linux system.

**Permanent fix:**

Edit `TacticalOps.sh` and add the following line before the command that launches the game:

```bash
export LD_PRELOAD="/usr/lib/libstdc++.so.6${LD_PRELOAD:+:$LD_PRELOAD}"
```

For example:

```bash
# Arch Linux audio compatibility fix
export LD_PRELOAD="/usr/lib/libstdc++.so.6${LD_PRELOAD:+:$LD_PRELOAD}"

# Start the game
$CMDLINE
```

After saving the script, launch the game normally:

```bash
./TacticalOps.sh
```

Keep the original audio configuration in `TacticalOps.ini`:

```ini
[Engine.Engine]
AudioDevice=ALAudio.ALAudioSubsystem
```

```ini
[Engine.GameEngine]
UseSound=True
```

**Note:** This workaround was successfully tested on Arch Linux. It does not require downgrading glibc or modifying system libraries. It is not guaranteed to work on every Linux distribution or future library version.

### 2. Dual monitor and fullscreen issues (Wayland / Hyprland)

**Symptoms:**

- The game opens across two monitors.
- The game freezes or displays a black screen during startup.
- Incorrect fullscreen resolution or window positioning.

**Solution (tested on Arch Linux / Hyprland):**

Edit `System/TacticalOps.ini`.

Locate the `[SDLDrv.SDLClient]` section and configure the desired resolution:

```ini
[SDLDrv.SDLClient]
WindowedViewportX=1920
WindowedViewportY=1080
WindowedColorBits=32
FullscreenViewportX=1920
FullscreenViewportY=1080
FullscreenColorBits=32
StartupFullscreen=False
```

Adjust the resolution to match your monitor.

Setting `StartupFullscreen=False` allows the game to start in windowed mode, avoiding the fullscreen behavior observed on the tested dual-monitor setup.

**Optional:** If you experience SDL-related display issues under Wayland, try launching the game through XWayland:

```bash
SDL_VIDEODRIVER=x11 ./TacticalOps.sh
```

This requires XWayland to be installed and available.

### 3. Rendering issues (OpenGL driver)

If you experience graphical issues, try switching to the XOpenGL rendering driver.

Edit `System/TacticalOps.ini`:

```ini
[Engine.Engine]
GameRenderDevice=XOpenGLDrv.XOpenGLRenderDevice
WindowedRenderDevice=XOpenGLDrv.XOpenGLRenderDevice
RenderDevice=XOpenGLDrv.XOpenGLRenderDevice
```

Make sure the corresponding rendering driver is available in your installation.

### 4. Disable audio temporarily

If the audio subsystem continues to crash, you can temporarily disable sound to troubleshoot other issues.

Edit `System/TacticalOps.ini`:

```ini
[Engine.GameEngine]
UseSound=False
```

This may allow the game to start without initializing the problematic audio subsystem.

To restore audio, change the setting back to:

```ini
UseSound=True
```

---

## Known limitations

- **Arch Linux:** Audio initialization may crash without the `LD_PRELOAD` workaround.
- **Wayland / Hyprland:** Fullscreen mode may behave incorrectly on dual-monitor setups. Windowed mode is recommended.
- **Other distributions:** Compatibility may vary depending on glibc, graphics drivers, SDL and audio libraries.

---

![TO-Linux](https://github.com/rdrgox/TacticalOps_Linux/assets/37422880/81e5523c-0cd0-43f9-b4fa-427a93f8b96e)

## Support

Discord: [Tactical Ops Community](https://discord.com/invite/EHMfnqr)

## Appreciation

Special thanks to **jo0Oey** for hosting the original files at [tactical-ops.eu](https://tactical-ops.eu).

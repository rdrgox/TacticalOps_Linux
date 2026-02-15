# Tactical Ops: Assault on Terror for Linux

## Tested on 
- Ubuntu 22.04 Lts 
- Fedora Linux 43
- Arch (audio not working)


> updated to 469e
This script is based on `TO-Fixed-Pack-v469e.zip` and `TOFP469e-Linux-amd64.zip` and automates the patch installation for `v3.4.0` and `v3.5.0`.

Original files can be found here:  
[tactical-ops.eu](https://tactical-ops.eu/to-aot-fixed-pack.php)

---

## Installation

```bash
chmod +x install.sh
./install.sh
```

### Run game

```bash
chmod +x TacticalOps/TO3X0/System/TacticalOps.sh
./TacticalOps/TO3X0/System/TacticalOps.sh
```

## Troubleshooting

Edit: TacticalOps.ini

Audio crash. change the audio engine:

```bash
[Engine.Engine]
AudioDevice=Audio.GenericAudioSubsystem
...
[Audio.GenericAudioSubsystem]
UseSurround=True
```


Video

```bash
[WinDrv.WindowsClient]
WindowedViewportX=1024
WindowedViewportY=768
WindowedColorBits=32
```

Rendering issues (OpenGL driver)

If you experience graphical issues, try switching to XOpenGLDrv.

```bash
[Engine.Engine]
GameRenderDevice=XOpenGLDrv.XOpenGLRenderDevice
WindowedRenderDevice=XOpenGLDrv.XOpenGLRenderDevice
RenderDevice=XOpenGLDrv.XOpenGLRenderDevice
```

Dual monitor issues

If the game behaves incorrectly on dual monitor setups, disable one monitor or force the game to run on the primary monitor.

```bash
[WinDrv.WindowsClient]
StartupFullscreen=False
```

![TO-Linux](https://github.com/rdrgox/TacticalOps_Linux/assets/37422880/81e5523c-0cd0-43f9-b4fa-427a93f8b96e)


## Support

Discord [Tactical Ops Community](https://discord.com/invite/EHMfnqr)

## Appreciation
Special thanks to **jo0Oey** for hosting the files [tactical-ops.eu](https://tactical-ops.eu)

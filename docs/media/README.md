# Images

Screenshots and the demo video used in the README.

## Required files

| File | Content |
|---|---|
| `dock.png` | The main image at the top — the dock, preferably over a wallpaper |
| `magnify.png` | The magnification wave with the mouse over an icon |
| `menu.png` | Right-click menu open, window list visible |
| `settings.png` | System Settings window, Desktop & Dock panel |
| `vertical.png` | Dock on the left edge |
| `demo.gif` | Minimize (Genie) and the magnification wave in motion |

## Capturing

Screenshot:

```
spectacle -b -r -o docs/media/dock.png     # select a region
spectacle -b -a -o docs/media/settings.png # active window
```

Screen recording (Spectacle's recording mode or OBS), then converting to
GIF:

```
ffmpeg -i recording.mp4 -vf "fps=20,scale=900:-1:flags=lanczos,\
split[a][b];[a]palettegen[p];[b][p]paletteuse" \
  -loop 0 docs/media/demo.gif
```

Keep the GIF under 8 MB; lower the `fps` and `scale` values if needed.

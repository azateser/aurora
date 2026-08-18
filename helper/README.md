# aurora-minimize-target

Reports dock icon positions to KWin so the Genie (magiclamp) minimize
animation targets the correct icon.

## Why it is needed

KWin's `Window.iconGeometry` is read-only and is only filled in from the
`org_kde_plasma_window_management` protocol. That protocol is hidden in
the Wayland registry; it is enabled with the `X-KDE-Wayland-Interfaces`
key in the `.desktop` file.

## Build

    wayland-scanner client-header plasma-window-management.xml \
        plasma-window-management-client-protocol.h
    wayland-scanner private-code plasma-window-management.xml \
        plasma-window-management-protocol.c
    wayland-scanner client-header wlr-layer-shell.xml \
        wlr-layer-shell-client-protocol.h
    wayland-scanner private-code wlr-layer-shell.xml \
        wlr-layer-shell-protocol.c
    wayland-scanner client-header \
        /usr/share/qt6/wayland/protocols/xdg-shell/xdg-shell.xml \
        xdg-shell-client-protocol.h
    wayland-scanner private-code \
        /usr/share/qt6/wayland/protocols/xdg-shell/xdg-shell.xml \
        xdg-shell-protocol.c

    gcc -O2 -o aurora-minimize-target aurora-minimize-target.c \
        plasma-window-management-protocol.c wlr-layer-shell-protocol.c \
        xdg-shell-protocol.c $(pkg-config --cflags --libs wayland-client)

## Permission

`~/.local/share/applications/aurora-minimize-target.desktop`:

    [Desktop Entry]
    Type=Application
    Name=Aurora Minimize Target
    Exec=<full path to the binary>
    NoDisplay=true
    X-KDE-Wayland-Interfaces=org_kde_plasma_window_management

Then run `kbuildsycoca6`. The Exec path must be the real (canonical) path
of the binary; a symlink or a wrapper script will not match.

## Usage

Reads lines from stdin:  `<uuid> <x> <y> <width> <height>`
The process must stay running; when it exits KWin drops the geometry.

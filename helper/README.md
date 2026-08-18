# aurora-minimize-target

Dock ikon konumlarini KWin'e bildirir; Genie (magiclamp) kucultme
animasyonunun dogru ikona gitmesini saglar.

## Neden gerekli

KWin'in `Window.iconGeometry`'si salt okunur ve yalnizca
`org_kde_plasma_window_management` protokolunden doldurulur. Bu protokol
Wayland registry'sinde gizlidir; `.desktop` dosyasindaki
`X-KDE-Wayland-Interfaces` anahtariyla acilir.

## Derleme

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

## Izin

`~/.local/share/applications/aurora-minimize-target.desktop`:

    [Desktop Entry]
    Type=Application
    Name=Aurora Minimize Target
    Exec=<ikilinin tam yolu>
    NoDisplay=true
    X-KDE-Wayland-Interfaces=org_kde_plasma_window_management

Sonrasinda `kbuildsycoca6` calistirin. Exec yolu ikilinin gercek
(canonical) yolu olmali; sembolik bag veya sarmalayici betik eslesmez.

## Kullanim

stdin'den satir okur:  `<uuid> <x> <y> <genislik> <yukseklik>`
Surec acik kalmali; kapaninca KWin geometriyi dusurur.

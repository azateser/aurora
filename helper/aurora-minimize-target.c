// Dock ikon konumlarini KWin'e bildirir; Genie efekti dogru yone gitsin diye.
// stdin'den satir satir okur:  <uuid> <x> <y> <w> <h>
// Wayland'da org_kde_plasma_window_management protokolunu kullanir.

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wayland-client.h>
#include "plasma-window-management-client-protocol.h"
#include "wlr-layer-shell-client-protocol.h"

static struct org_kde_plasma_window_management *mgmt;
static struct wl_surface *anchor;
static struct wl_compositor *comp;
static struct zwlr_layer_shell_v1 *layers;
static struct zwlr_layer_surface_v1 *lsurf;
static int configured;

#define MAXW 256
static struct { char uuid[64]; struct org_kde_plasma_window *w; } windows[MAXW];
static int nwin;

static void nop() {}

static void ls_configure(void *d, struct zwlr_layer_surface_v1 *s,
                         uint32_t serial, uint32_t w, uint32_t h) {
    (void)d; (void)w; (void)h;
    zwlr_layer_surface_v1_ack_configure(s, serial);
    configured = 1;
}

static const struct org_kde_plasma_window_listener win_listener = {
    .title_changed = (void *)nop, .app_id_changed = (void *)nop,
    .state_changed = (void *)nop, .virtual_desktop_changed = (void *)nop,
    .themed_icon_name_changed = (void *)nop, .unmapped = (void *)nop,
    .initial_state = (void *)nop, .parent_window = (void *)nop,
    .geometry = (void *)nop, .icon_changed = (void *)nop,
    .pid_changed = (void *)nop, .virtual_desktop_entered = (void *)nop,
    .virtual_desktop_left = (void *)nop, .application_menu = (void *)nop,
    .activity_entered = (void *)nop, .activity_left = (void *)nop,
    .resource_name_changed = (void *)nop,
    .client_geometry = (void *)nop,
};

static void mgmt_window_with_uuid(void *d, struct org_kde_plasma_window_management *m,
                                  uint32_t id, const char *uuid) {
    (void)d;
    struct org_kde_plasma_window *w =
        org_kde_plasma_window_management_get_window_by_uuid(m, uuid);
    if (!w) return;
    org_kde_plasma_window_add_listener(w, &win_listener, NULL);
    if (nwin < MAXW) {
        windows[nwin].w = w;
        snprintf(windows[nwin].uuid, 64, "%s", uuid);
        nwin++;
    }
    (void)id;
}

static const struct org_kde_plasma_window_management_listener mgmt_listener = {
    .show_desktop_changed = (void *)nop,
    .window = (void *)nop,
    .stacking_order_changed = (void *)nop,
    .stacking_order_uuid_changed = (void *)nop,
    .window_with_uuid = mgmt_window_with_uuid,
};

static void reg_global(void *d, struct wl_registry *r, uint32_t name,
                       const char *iface, uint32_t ver) {
    (void)d; (void)ver;
    if (!strcmp(iface, "org_kde_plasma_window_management"))
        mgmt = wl_registry_bind(r, name, &org_kde_plasma_window_management_interface, 16);
    else if (!strcmp(iface, "wl_compositor"))
        comp = wl_registry_bind(r, name, &wl_compositor_interface, 4);
    else if (!strcmp(iface, "zwlr_layer_shell_v1"))
        layers = wl_registry_bind(r, name, &zwlr_layer_shell_v1_interface, 1);
}

static const struct wl_registry_listener reg_listener = {
    .global = reg_global, .global_remove = (void *)nop,
};

int main(void) {
    struct wl_display *dpy = wl_display_connect(NULL);
    if (!dpy) { fprintf(stderr, "wayland baglantisi yok\n"); return 1; }

    struct wl_registry *reg = wl_display_get_registry(dpy);
    wl_registry_add_listener(reg, &reg_listener, NULL);
    wl_display_roundtrip(dpy);

    if (!mgmt || !comp) {
        fprintf(stderr, "plasma-window-management yok\n");
        return 1;
    }
    org_kde_plasma_window_management_add_listener(mgmt, &mgmt_listener, NULL);
    wl_display_roundtrip(dpy);
    wl_display_roundtrip(dpy);
    fprintf(stderr, "kayitli pencere: %d\n", nwin);
    for (int i = 0; i < nwin; i++) fprintf(stderr, "  [%s]\n", windows[i].uuid);

    anchor = wl_compositor_create_surface(comp);

    if (layers) {
        lsurf = zwlr_layer_shell_v1_get_layer_surface(
            layers, anchor, NULL, ZWLR_LAYER_SHELL_V1_LAYER_BACKGROUND,
            "aurora-minimize-target");
        static const struct zwlr_layer_surface_v1_listener ls = {
            .configure = ls_configure, .closed = (void *)nop,
        };
        zwlr_layer_surface_v1_add_listener(lsurf, &ls, NULL);
        zwlr_layer_surface_v1_set_size(lsurf, 1, 1);
        zwlr_layer_surface_v1_set_anchor(lsurf,
            ZWLR_LAYER_SURFACE_V1_ANCHOR_TOP | ZWLR_LAYER_SURFACE_V1_ANCHOR_LEFT);
        zwlr_layer_surface_v1_set_exclusive_zone(lsurf, -1);
        wl_surface_commit(anchor);
        while (!configured) wl_display_dispatch(dpy);
        fprintf(stderr, "panel hazir\n");
    } else {
        fprintf(stderr, "layer-shell yok\n");
    }

    char line[256];
    while (fgets(line, sizeof line, stdin)) {
        char uuid[64];
        int x, y, w, h;
        if (sscanf(line, "%63s %d %d %d %d", uuid, &x, &y, &w, &h) != 5) continue;

        wl_display_roundtrip(dpy);
        int found = 0;
        for (int i = 0; i < nwin; i++) {
            if (strcmp(windows[i].uuid, uuid)) continue;
            org_kde_plasma_window_set_minimized_geometry(
                windows[i].w, anchor, x, y, w, h);
            wl_display_flush(dpy);
            wl_display_roundtrip(dpy);
            found = 1;
            fprintf(stderr, "set %s -> %d,%d %dx%d\n", uuid, x, y, w, h);
            break;
        }
        if (!found) fprintf(stderr, "uuid bulunamadi: %s (kayitli=%d)\n", uuid, nwin);
    }
    return 0;
}

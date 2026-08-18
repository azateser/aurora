// Aurora — dock için pencere işlemleri.
// KWin, wlr-foreign-toplevel protokolünü desteklemediğinden pencere
// listesi, odaklama ve kapatma bu script üzerinden yapılır.
//
// Dock, komutları ~/.cache/aurora/cmd dosyasına yazar; script onu
// izler ve uygular. Pencere listesini ~/.cache/aurora/windows'a yazar.

function windowList() {
    return workspace.windowList ? workspace.windowList()
                                : workspace.clientList();
}

function idOf(w) {
    var id = (w.desktopFileName || w.resourceClass || "").toString();
    return id.toLowerCase().replace(/\.desktop$/, "");
}

function isNormal(w) {
    return w && !w.skipTaskbar && !w.desktopWindow && !w.dock
             && !w.utility && !w.splash;
}

// ── Dışa aktarılan işlemler ──────────────────────────────────────

function focusApp(appId) {
    var list = windowList();
    var target = null;
    for (var i = 0; i < list.length; i++) {
        var w = list[i];
        if (!isNormal(w)) continue;
        if (idOf(w) !== appId) continue;
        // Önce görünür olanı seç
        if (!w.minimized) { target = w; break; }
        if (!target) target = w;
    }
    if (!target) return false;

    if (target.minimized) target.minimized = false;
    workspace.activeWindow = target;
    return true;
}

function quitApp(appId) {
    var list = windowList();
    var hit = false;
    for (var i = 0; i < list.length; i++) {
        var w = list[i];
        if (!isNormal(w) || idOf(w) !== appId) continue;
        w.closeWindow();
        hit = true;
    }
    return hit;
}

function hideApp(appId) {
    var list = windowList();
    for (var i = 0; i < list.length; i++) {
        var w = list[i];
        if (!isNormal(w) || idOf(w) !== appId) continue;
        w.minimized = true;
    }
}

function showAll(appId) {
    var list = windowList();
    for (var i = 0; i < list.length; i++) {
        var w = list[i];
        if (!isNormal(w) || idOf(w) !== appId) continue;
        if (w.minimized) w.minimized = false;
    }
}

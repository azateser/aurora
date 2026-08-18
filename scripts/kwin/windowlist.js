// Aurora — açık pencerelerin uygulama kimliklerini kwinrc'ye yazar.
// KWin wlr-foreign-toplevel desteklemediğinden pencere bilgisi
// buradan alınır; dock bu anahtarı okur.

function collect() {
    var seen = {}, out = [];
    var list = workspace.windowList ? workspace.windowList()
                                    : workspace.clientList();
    for (var i = 0; i < list.length; i++) {
        var w = list[i];
        if (!w || w.skipTaskbar || w.desktopWindow || w.dock) continue;
        var id = (w.desktopFileName || w.resourceClass || "").toString()
                 .toLowerCase();
        if (!id || seen[id]) continue;
        seen[id] = true;
        out.push(id);
    }
    return out.join(",");
}

function publish() {
    callDBus("org.kde.KWin", "/Scripting", "org.kde.kwin.Scripting",
             "setConfig", "auroraWindows", collect());
}

workspace.windowAdded.connect(publish);
workspace.windowRemoved.connect(publish);
publish();

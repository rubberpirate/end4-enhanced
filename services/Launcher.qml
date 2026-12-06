pragma Singleton
// Adapted from Nebula's launcher; attribution and AGPL-3.0 license: modules/ii/launcher/.

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.models

Singleton {
    id: root

    readonly property int appSlots: 8
    readonly property int commandSlots: commands.length
    property string query: ""
    property string picker: ""
    readonly property bool wallpaperMode: picker === "wallpaper"
    readonly property bool themeMode: picker === "theme"
    readonly property bool commandMode: picker === "" && query.startsWith(">")
    readonly property string search: (commandMode ? query.slice(1) : query).trim().toLowerCase()
    signal clearRequested()
    readonly property int slots: commandMode ? commandSlots : appSlots
    readonly property bool fullCatalog: Config.options.launcher.skin === "omnitrix"
    readonly property var apps: AppSearch.list.filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    readonly property var commands: [
        { name: Translation.tr("Theme"), iconName: "palette", keepOpen: true, execute: () => root.enterPicker("theme") },
        { name: Translation.tr("Wallpaper"), iconName: "wallpaper", keepOpen: true, execute: () => root.enterPicker("wallpaper") },
        { name: Translation.tr("Settings"), iconName: "settings", execute: () => GlobalStates.settingsOpen = true },
        { name: Translation.tr("Lock"), iconName: "lock", execute: () => Session.lock() },
        { name: Translation.tr("Sleep"), iconName: "bedtime", execute: () => Session.suspend() },
        { name: Translation.tr("Restart"), iconName: "restart_alt", execute: () => Session.reboot() },
        { name: Translation.tr("Shutdown"), iconName: "power_settings_new", execute: () => Session.poweroff() },
        { name: Translation.tr("Log out"), iconName: "logout", execute: () => Session.logout() }
    ]

    // Reuse end4's search providers, including settings, math and shell prefixes.
    onQueryChanged: {
        if (!commandMode && picker === "") LauncherSearch.query = query;
    }

    readonly property var wallpaperItems: Wallpapers.wallpapers.filter(path => Wallpapers.extensions.some(ext => path.toLowerCase().endsWith("." + ext))).map(path => ({
        kind: "wallpaper", id: "wallpaper:" + path, name: path.split("/").pop().replace(/\.[^.]+$/, ""), path
    }))
    readonly property var themeItems: [{ kind: "theme", id: "scheme:material", scheme: "", name: Translation.tr("Material"), previewColor: Appearance.m3colors.m3primary }].concat(ColorSchemes.schemeIds.map(id => {
        const scheme = ColorSchemes.schemes[id];
        const accents = scheme.accents?.[Appearance.m3colors.darkmode ? "dark" : "light"] ?? {};
        return { kind: "theme", id: "scheme:" + id, scheme: id, name: scheme.name, previewColor: accents[scheme.defaults?.primary] ?? Appearance.m3colors.m3primary };
    }))

    function imageSource(path) { return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : ""; }
    function enterPicker(mode) {
        picker = mode;
        query = "";
        if (mode === "wallpaper") Wallpapers.load();
        else ColorSchemes.reload();
        clearRequested();
    }
    function openWallpapers() {
        if (Config.options.launcher.useLegacy || GlobalStates.groupedLauncher) {
            GlobalStates.overviewOpen = false;
            Wallpapers.toggleSelector();
            return;
        }
        root.open();
        root.enterPicker("wallpaper");
    }
    function reset() { picker = ""; query = ""; }

    readonly property var results: {
        if (wallpaperMode) return wallpaperItems.filter(item => item.name.toLowerCase().includes(search));
        if (themeMode) return themeItems.filter(item => item.name.toLowerCase().includes(search));
        if (commandMode) {
            return commands.filter(c => c.name.toLowerCase().includes(search));
        }
        if (query.trim() !== "") return fullCatalog ? LauncherSearch.results : LauncherSearch.results.slice(0, appSlots);
        const recent = Persistent.states.launcherRecentApps.map(id => apps.find(e => e.id === id)).filter(Boolean);
        const catalog = recent.concat(apps.filter(e => !recent.includes(e)));
        return (fullCatalog ? catalog : catalog.slice(0, appSlots)).map(entry => ({
            id: entry.id,
            name: entry.name,
            iconName: entry.icon,
            iconType: LauncherSearchResult.IconType.System,
            execute: () => {
                if (!entry.runInTerminal) entry.execute();
                else Quickshell.execDetached(["bash", "-c", `${Config.options.apps.terminal} -e '${StringUtils.shellSingleQuoteEscape(entry.command.join(' '))}'`]);
            }
        }));
    }

    function close() { GlobalStates.closeAppLauncher(); }
    function open() { reset(); GlobalStates.openAppLauncher(); }
    function toggle() { if (Config.options.launcher.useLegacy || GlobalStates.groupedLauncher) GlobalStates.toggleAppLauncher(); else GlobalStates.launcherOpen ? close() : open(); }

    function activate(item) {
        if (!item) return;
        if (item.kind === "wallpaper") { close(); Wallpapers.apply(item.path); return; }
        if (item.kind === "theme") { close(); ColorSchemes.setScheme(item.scheme, false); return; }
        if (!item.keepOpen) close();
        item.execute();
        if (item.id && item.iconType === LauncherSearchResult.IconType.System) {
            Persistent.states.launcherRecentApps = [item.id, ...Persistent.states.launcherRecentApps.filter(id => id !== item.id)].slice(0, 20);
        }
    }

    Connections {
        target: GlobalStates
        function onScreenLockedChanged() { if (GlobalStates.screenLocked) root.close(); }
    }

    property string workspaceKey: ""
    property string monitorKey: ""
    Component.onCompleted: {
        workspaceKey = String(WM.activeWorkspace?.id ?? "");
        monitorKey = String(WM.focusedMonitor?.name ?? "");
    }
    Connections {
        target: WM
        function onActiveWorkspaceChanged() {
            const next = String(WM.activeWorkspace?.id ?? "");
            if (root.workspaceKey !== "" && next !== "" && next !== root.workspaceKey) root.close();
            root.workspaceKey = next;
        }
        function onFocusedMonitorChanged() {
            const next = String(WM.focusedMonitor?.name ?? "");
            if (root.monitorKey !== "" && next !== "" && next !== root.monitorKey) root.close();
            root.monitorKey = next;
        }
    }

    IpcHandler {
        target: "launcher"
        function wallpapers(): void { root.open(); root.enterPicker("wallpaper"); }
        function themes(): void { root.open(); root.enterPicker("theme"); }
        function toggle(): void { root.toggle(); }
        function open(): void { root.open(); }
        function close(): void { root.close(); }
    }
}

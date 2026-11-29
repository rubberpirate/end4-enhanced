import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.ii.bar
import qs.modules.ii.launcher
import qs.modules.ii.overview
import qs.modules.ii.wallpaperSelector

ShellRoot {
    id: root
    property bool failed: false
    property var firstApp: null

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("FAIL: " + message);
        }
    }

    function findItem(parent, predicate) {
        if (predicate(parent)) return parent;
        for (const child of parent.data ?? parent.children ?? []) {
            const found = findItem(child, predicate);
            if (found) return found;
        }
        return null;
    }

    LauncherWindow { id: launcher }
    Overview {}
    LauncherButton { id: barButton; parent: launcher.contentItem; visible: false }

    Timer {
        interval: 1200
        running: true
        onTriggered: {
            Wallpapers.directory = "file://" + Quickshell.env("LAUNCHER_TEST_WALLPAPERS");
            Launcher.open();
            root.findItem(launcher.contentItem, item => item.objectName === "launcherWheel").enabled = false;
            root.check(Launcher.results.length > 0 && Launcher.results.length <= 8, "initial app results");
            root.firstApp = Launcher.results[0];
        }
    }

    Timer {
        interval: 2200
        running: true
        onTriggered: {
            root.check(launcher.progress === 1 && launcher.visible, "open animation finishes");
            const input = root.findItem(launcher.contentItem, item => typeof item.selectAll === "function");
            root.check(input !== null && input.activeFocus, "search input has keyboard focus");
            input.text = root.firstApp.name;
            root.check(Launcher.results.some(e => e.id === root.firstApp.id), "typing finds app");
            const previousStyle = Config.options.settings.style;
            Config.options.wallpaperSelector.useSystemFileDialog = false;
            for (const style of ["dashboard", "default"]) {
                Config.options.settings.style = style;
                input.text = "wallpaper";
                root.check(Launcher.results[0]?.iconName === "wallpaper", "wallpaper chooser is discoverable with " + style + " settings");
            }
            Config.options.settings.style = previousStyle;
            input.text = Config.options.search.prefix.action + "wallpaper";
            const wallpaperAction = Launcher.results.find(e => e.name === input.text);
            root.check(wallpaperAction !== undefined, "wallpaper action exists");
            Launcher.activate(wallpaperAction);
            root.check(Launcher.wallpaperMode && GlobalStates.launcherOpen && !GlobalStates.wallpaperSelectorOpen, "wallpaper action stays inside launcher");
            root.check(Launcher.results.length === 12, "inline picker exposes more than eight wallpapers");
            launcher.step(-1, false);
            root.check(launcher.cursor === 11, "inline wallpaper navigation wraps through full collection");
            Launcher.query = "wallpaper 03";
            root.check(Launcher.results.length === 1 && Launcher.results[0].path.endsWith("03.svg"), "inline picker filters wallpaper names");
            Launcher.close();
            Launcher.open();
            input.text = ">";
            root.check(Launcher.results.length === 8 && Launcher.slots === 8, "eight commands including wallpaper");
            launcher.step(-1, false);
            root.check(launcher.cursor === 7, "reverse navigation wraps");
            launcher.step(1, false);
            root.check(launcher.cursor === 0, "forward navigation wraps");
            input.text = ">Wallpaper";
            root.check(Launcher.results.length === 1 && Launcher.results[0].iconName === "wallpaper", "fresh config includes Wallpaper command");
            Launcher.activate(Launcher.results[0]);
            root.check(Launcher.wallpaperMode && GlobalStates.launcherOpen && !GlobalStates.wallpaperSelectorOpen, "Wallpaper command opens inline picker");
            Launcher.close();
            Launcher.open();
            input.text = ">Settings";
            root.check(Launcher.results.length === 1, "command filtering");
        }
    }

    Timer {
        interval: 4200
        running: true
        onTriggered: {
            const top = root.findItem(launcher.contentItem, item => item.shownEntry !== undefined && item.selected);
            root.check(top?.shownEntry?.name === Launcher.results[0]?.name, "same-slot result swaps update label and action");
            root.check(top?.scale === 1, "result swap returns icons to full size: " + top?.scale);
            Launcher.query = ">no-such-command";
            launcher.step(1, false);
            root.check(Launcher.results.length === 0, "empty command results");
            Launcher.activate(null);
            root.check(GlobalStates.launcherOpen, "empty activation stays open");
            Launcher.close();
            root.check(launcher.visible, "window remains visible during exit");
            reopenTimer.restart();
        }
    }

    Timer {
        id: reopenTimer
        interval: 200
        onTriggered: { Launcher.open(); checkReopenTimer.restart(); }
    }

    Timer {
        id: checkReopenTimer
        interval: 1100
        onTriggered: {
            root.check(launcher.progress === 1 && Launcher.query === "", "reopening reverses exit and clears query: " + launcher.progress + " / " + Launcher.query);
            GlobalStates.overviewOpen = true;
            root.check(!GlobalStates.launcherOpen, "overview closes launcher");
            Launcher.open();
            root.check(!GlobalStates.overviewOpen, "launcher closes overview");
            Launcher.close();
            finishTimer.restart();
        }
    }

    Timer {
        id: finishTimer
        interval: 700
        onTriggered: {
            root.check(!launcher.visible && launcher.progress === 0, "close animation ends and window hides");
            Config.options.launcher.useLegacy = true;
            barButton.click();
            root.check(GlobalStates.overviewOpen && !GlobalStates.launcherOpen && barButton.toggled, "top-bar button opens old launcher and reflects state");
            barButton.click();
            root.check(!GlobalStates.overviewOpen, "top-bar button toggles old launcher closed");
            Launcher.open();
            root.check(GlobalStates.overviewOpen && !GlobalStates.launcherOpen, "launcher IPC controller respects old launcher setting");
            Launcher.close();
            root.check(!GlobalStates.overviewOpen, "old launcher closes through controller");
            GlobalStates.toggleAppLauncher();
            root.check(GlobalStates.overviewOpen, "keyboard and dock route opens old launcher");
            Config.options.launcher.useLegacy = false;
            root.check(!GlobalStates.overviewOpen, "changing launcher closes previous UI");
            barButton.click();
            root.check(GlobalStates.launcherOpen && !GlobalStates.overviewOpen && barButton.toggled, "top-bar button returns to Clover");
            Launcher.close();
            if (!root.failed) console.log("LAUNCHER CHECK PASSED");
            Qt.quit();
        }
    }
}

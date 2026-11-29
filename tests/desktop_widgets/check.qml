import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.modules.common
import qs.modules.ii.background

ShellRoot {
    id: root
    property bool failed: false

    function check(condition, message) {
        if (!condition) {
            failed = true;
            console.error("FAIL: " + message);
        }
    }

    function findItem(item, predicate) {
        if (predicate(item)) return item;
        for (const child of item.children ?? []) {
            const found = findItem(child, predicate);
            if (found) return found;
        }
        return null;
    }

    function widget(key) {
        return findItem(widgets, item => item.configEntryName === key);
    }

    function card(item) {
        return findItem(item, child => child.solidColor !== undefined && child.blurred !== undefined);
    }

    PanelWindow {
        id: preview
        implicitWidth: 1200
        implicitHeight: 800
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "end4-widgets-test"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            id: wallpaper
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#325c63" }
                GradientStop { position: 1; color: "#b58551" }
            }
            Repeater {
                model: 24
                Rectangle {
                    required property int index
                    x: index * 50
                    width: 12
                    height: wallpaper.height
                    color: "#5083a29a"
                }
            }
        }

        WidgetsLoader {
            id: widgets
            anchors.fill: parent
            screen: ({name: "test", width: 1200, height: 800})
            wallpaperItem: wallpaper
            wallpaperSafetyTriggered: false
        }
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: {
            const ducky = root.widget("ducky");
            const path = Quickshell.env("WIDGETS_CHECK_IMAGE");
            if (ducky && path) ducky.grabToImage(result => result.saveToFile(path + ".ducky.png"));
        }
    }

    Timer {
        interval: 1800
        running: true
        onTriggered: {
            for (const key of ["github", "devices", "screentime", "ducky", "imageCard", "clock", "timers", "worldClock"]) {
                const item = root.widget(key);
                root.check(item !== null, key + " loads");
                if (!item) continue;
                const surface = root.card(item);
                root.check(surface !== null && surface.blurred, key + " follows blur setting");
                if (surface) root.check(surface.color.a === 0, key + " has no opaque fill over blur");
            }
            for (const key of ["battery", "customImage"]) {
                const item = root.widget(key);
                root.check(item !== null, key + " loads");
                if (item) root.check(root.findItem(item, child => child.blurSource === wallpaper && child.blurRadius !== undefined && child.visible) !== null, key + " blurs within its shape");
            }
            const ducky = root.widget("ducky");
            if (ducky) {
                const image = root.findItem(ducky, child => String(child.source ?? "").endsWith("psyduck.gif"));
                root.check(image !== null && image.status === Image.Ready && image.playing, "bundled duck animation loads and plays");
                root.check(root.findItem(ducky, child => child.text === "Buffer ducky") === null, "ducky has no card header");
                root.check(root.findItem(ducky, child => child.text === ducky.speechText) !== null, "headache speech is visible");
                ducky.sizeMode = "1x4";
            }
            Config.options.background.widgets.blurWidgets = false;
            for (const key of ["github", "devices", "screentime", "ducky", "clock", "timers"]) {
                const item = root.widget(key);
                if (!item) continue;
                const surface = root.card(item);
                root.check(surface !== null && !surface.blurred && surface.color === surface.solidColor, key + " restores solid appearance");
            }
            Config.options.background.widgets.blurWidgets = true;
        }
    }

    Timer {
        interval: 2600
        running: true
        onTriggered: {
            const ducky = root.widget("ducky");
            if (ducky) root.check(ducky.width === 380 && ducky.height === 130, "ducky keeps horizontal layout");
            const path = Quickshell.env("WIDGETS_CHECK_IMAGE");
            if (path) widgets.grabToImage(result => result.saveToFile(path));
        }
    }

    Timer {
        interval: 2900
        running: true
        onTriggered: {
            Config.options.background.widgets.glass.enable = true;
            for (const key of ["github", "devices", "screentime", "ducky"]) {
                const item = root.widget(key);
                if (item) root.check(root.card(item)?.color.a === 0, key + " keeps transparent fill with glass enabled");
            }
        }
    }

    Timer {
        interval: 3100
        running: true
        onTriggered: {
            if (!root.failed) console.log("DESKTOP WIDGETS CHECK PASSED");
            Qt.quit();
        }
    }
}

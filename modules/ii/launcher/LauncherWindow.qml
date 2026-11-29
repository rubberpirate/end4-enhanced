// Adapted from Nebula by LilaccFlowerr (AGPL-3.0); see README.md and LICENSE.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.services
import qs
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.widgets.shapes
import "Curves.js" as Curves

PanelWindow {
    id: window

    readonly property bool open: GlobalStates.launcherOpen
    readonly property bool omnitrix: Config.options.launcher.skin === "omnitrix"
    readonly property real skinScale: Math.max(0.1, Math.min(0.82, (height - 48) / 680, (width - 48) / 620))
    property real progress: 0
    readonly property real pillT: Curves.phase(progress, 0.45, 0.45)

    NumberAnimation {
        id: openAnim
        target: window
        property: "progress"
        to: 1
        duration: LauncherStyle.slow + LauncherStyle.medium
        easing.type: Easing.Linear
    }

    NumberAnimation {
        id: closeAnim
        target: window
        property: "progress"
        to: 0
        duration: LauncherStyle.slow
        easing.type: Easing.Linear
    }

    visible: open || progress > 0
    screen: Quickshell.screens.find(s => s.name === WM.focusedMonitor?.name) ?? Quickshell.screens[0]

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property int selected: 0
    property int cursor: 0
    property int turns: 0
    readonly property var results: Launcher.results
    readonly property bool infinite: results.length > Launcher.slots
    onResultsChanged: {
        const current = Launcher.wallpaperMode ? results.findIndex(item => item.path === Config.options.background.wallpaperPath)
            : Launcher.themeMode ? results.findIndex(item => item.scheme === ColorSchemes.current) : 0;
        cursor = Math.max(0, current);
        selected = infinite ? 0 : cursor;
        turns = 0;
    }
    Connections {
        target: Launcher
        function onClearRequested() { input.text = ""; input.forceActiveFocus(); }
    }

    property bool rushing: false

    function step(delta, repeat) {
        rushing = repeat;
        if (repeat) rushTimer.restart();
        if (results.length === 0) return;
        cursor = (cursor + delta + results.length) % results.length;
        const slots = Math.min(9, results.length);
        selected = omnitrix ? ((selected + delta) % slots + slots) % slots : infinite ? (selected + delta + Launcher.slots) % Launcher.slots : cursor;
        turns += delta;
    }

    function selectIndex(index) {
        let delta = index - cursor;
        if (delta > results.length / 2) delta -= results.length;
        if (delta < -results.length / 2) delta += results.length;
        step(delta, false);
    }

    onOmnitrixChanged: {
        cursor = 0;
        selected = 0;
        turns = 0;
        if (open) Qt.callLater(() => input.forceActiveFocus());
    }

    Timer {
        id: rushTimer
        interval: LauncherStyle.medium
        onTriggered: window.rushing = false
    }

    Component.onCompleted: { if (open) beginOpen(); }

    function beginOpen() {
        input.text = "";
        Launcher.reset();
        selected = 0;
        cursor = 0;
        turns = 0;
        closeAnim.stop();
        openAnim.restart();
        Qt.callLater(() => input.forceActiveFocus());
    }

    onOpenChanged: {
        if (open) {
            beginOpen();
        } else {
            openAnim.stop();
            closeAnim.restart();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(window.omnitrix ? "#020601" : Appearance.m3colors.m3scrim, (window.omnitrix ? 0.18 : LauncherStyle.backdropDim) * window.progress)

        MouseArea {
            anchors.fill: parent
            onClicked: Launcher.close()
        }
    }

    WheelHandler {
        objectName: "launcherWheel"
        property real delta: 0

        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            delta += event.angleDelta.y;
            if (Math.abs(delta) < 120) return;
            window.step(delta < 0 ? 1 : -1, false);
            delta = 0;
        }
    }

    Item {
        id: cloverGlow
        visible: !window.omnitrix

        readonly property real pad: ring.width * LauncherStyle.glassPad

        x: ring.x - pad
        y: ring.y - pad
        width: ring.width + pad * 2
        height: ring.height + pad * 2

        Rectangle {
            id: cloverLight
            anchors.fill: parent
            visible: false
            layer.enabled: true
            gradient: Gradient {
                GradientStop { position: cloverGlow.pad / cloverGlow.height; color: Qt.rgba(1, 1, 1, LauncherStyle.glassLight) }
                GradientStop { position: (cloverGlow.pad + ring.height * 0.55) / cloverGlow.height; color: Qt.rgba(1, 1, 1, 0) }
            }
        }

        Item {
            id: cloverLightMask
            anchors.fill: parent
            visible: false
            layer.enabled: true

            ShapeCanvas {
                x: cloverGlow.pad
                y: cloverGlow.pad
                width: ring.width
                height: ring.height
                scale: ring.clover.scale
                rotation: ring.clover.rotation
                roundedPolygon: ring.clover.roundedPolygon
                animation: NumberAnimation { duration: LauncherStyle.island; easing.type: Easing.OutBack; easing.overshoot: LauncherStyle.overshoot }
                color: "black"
            }
        }

        MultiEffect {
            anchors.fill: parent
            source: cloverLight
            maskEnabled: true
            maskSource: cloverLightMask
        }
    }

    LauncherRing {
        id: ring
        visible: !window.omnitrix
        anchors.centerIn: parent
        intro: window.progress
        selected: window.omnitrix ? 0 : Math.min(window.selected, Launcher.slots - 1)
        cursor: window.cursor
        infinite: window.infinite
        rushing: window.rushing
    }

    Loader {
        anchors.centerIn: parent
        active: window.omnitrix
        sourceComponent: OmnitrixRing {
            intro: window.progress
            cursor: window.cursor
            selected: window.selected
            turns: window.turns
            rushing: window.rushing
            scale: window.skinScale
            onSelectRequested: index => window.selectIndex(index)
        }
    }

    Rectangle {
        id: pill
        anchors.centerIn: parent
        anchors.verticalCenterOffset: window.omnitrix ? 318 * window.skinScale : ring.shownWall * LauncherStyle.wallpaperPillOffset
        width: LauncherStyle.searchHeight + ((window.omnitrix ? 248 : LauncherStyle.searchWidth) - LauncherStyle.searchHeight) * Math.max(0, Curves.back(window.pillT, LauncherStyle.overshoot))
        height: LauncherStyle.searchHeight
        scale: Math.min(1, window.pillT * 4) * (window.omnitrix ? window.skinScale : 1)
        radius: height / 2
        color: window.omnitrix ? "#081005" : Appearance.m3colors.m3surfaceContainerLowest
        border.width: 1
        border.color: window.omnitrix ? "#77b831" : Appearance.m3colors.m3outlineVariant

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            opacity: input.opacity
            text: "search"
            font.family: Fonts.iconMaterialFamily
            font.pixelSize: LauncherStyle.searchIconSize
            color: window.omnitrix ? "#aaff32" : Appearance.m3colors.m3onSurfaceVariant
        }

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 12 + LauncherStyle.searchIconSize + 8
            anchors.rightMargin: 16
            focus: window.open
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            opacity: Math.max(0, window.pillT * 3 - 2)
            color: text === ">" ? "transparent" : window.omnitrix ? "#e6ffc7" : Appearance.m3colors.m3onSurface
            selectionColor: window.omnitrix ? "#508317" : Appearance.m3colors.m3primary
            font.family: Appearance.font.family.main
            font.pixelSize: 14
            onTextChanged: Launcher.query = text

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) Launcher.close();
                else if (event.key === Qt.Key_Backspace && input.text === "" && Launcher.picker !== "") { Launcher.picker = ""; input.text = ">"; }
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) window.step(-1, event.isAutoRepeat);
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down || event.key === Qt.Key_Tab) window.step(1, event.isAutoRepeat);
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) Launcher.activate(window.results[window.cursor]);
                else return;
                event.accepted = true;
            }
        }

        Text {
            x: input.x
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === "" || input.text === ">"
            text: Launcher.wallpaperMode ? Translation.tr("Wallpapers") : Launcher.themeMode ? Translation.tr("Themes") : input.text === ">" ? "> " + Translation.tr("Commands") : Translation.tr("Search")
            color: window.omnitrix ? "#adca94" : Appearance.m3colors.m3onSurfaceVariant
            opacity: input.opacity
            font: input.font
        }
    }
}

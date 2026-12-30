pragma ComponentBehavior: Bound

import qs
import qs.modules.common
import qs.modules.common.functions
import qs.services
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes

FocusScope {
    id: root

    signal browseRequested()

    property bool opened: GlobalStates.wallpaperSelectorOpen
    property string monitorName: ""
    readonly property int sectors: 12
    readonly property int preloadSlots: 20
    readonly property real pitch: 2 * Math.PI / sectors
    readonly property int flowerSize: 64
    property point pointerOrigin: Qt.point(-1, -1)
    property bool controlHeld: false
    readonly property vector2d pivot: {
        const insetX = Math.min(flowerSize / 2, width / 2);
        const insetY = Math.min(flowerSize / 2, height / 2);
        const x = pointerOrigin.x >= 0 ? pointerOrigin.x : width / 2;
        const y = pointerOrigin.y >= 0 ? pointerOrigin.y : 46;
        return Qt.vector2d(Math.max(insetX, Math.min(width - insetX, x)),
            Math.max(insetY, Math.min(height - insetY, y)));
    }
    readonly property int closeDuration: 380
    readonly property vector2d viewport: Qt.vector2d(width, height)
    property real reveal: shown && opened && !browsing ? 1 : 0
    property real counterLead: shown && opened && !browsing ? 1 : 0
    readonly property real revealRadius: reveal * (Math.hypot(Math.max(pivot.x, width - pivot.x),
        Math.max(pivot.y, height - pivot.y)) + 2)
    readonly property bool animate: Config.options.hyprland.animations.enable && !Appearance.reducedMotion
    readonly property color surface: Qt.rgba(Appearance.colors.colLayer1.r,
        Appearance.colors.colLayer1.g, Appearance.colors.colLayer1.b, 1)
    readonly property color foreground: Appearance.colors.colOnLayer1
    property list<string> paths: []
    property var failedPaths: new Set()
    property var pendingFailures: new Set()
    readonly property var matches: {
        const query = filter.text.trim().toLowerCase();
        const safety = Config.options.workSafety;
        if (safety.enable.wallpaper && StringUtils.stringListContainsSubstring(
            Network.networkName.toLowerCase(), safety.triggerCondition.networkNameKeywords))
            return [];
        return paths.filter(path =>
            !failedPaths.has(path)
            && (!safety.enable.wallpaper || !StringUtils.stringListContainsSubstring(
                path.toLowerCase(), safety.triggerCondition.fileKeywords))
            && (!query || FileUtils.fileNameForPath(path).toLowerCase().includes(query)));
    }
    property int selection: 0
    property real position: 0
    property real velocity: 0
    property real trackpadOffset: 0
    readonly property real destination: selection + trackpadOffset
    readonly property int selectedEntry: matches.length > 1 ? centerEntryAt(position) : selection
    readonly property int selectedIndex: matches.length ? wrap(selectedEntry, matches.length) : -1
    readonly property string selectedPath: matches[selectedIndex] ?? ""
    property bool inspecting: false
    property bool shown: false
    property bool browsing: false
    property string applyingPath: ""
    property real applyingAngle: 0
    property real fillProgress: 0
    property bool backgroundReady: false
    property real scrollRemainder: 0
    property int createdTextures: 0
    readonly property var selectedTexture: textureFor(selectedEntry)
    readonly property bool canApply: selectedPath !== "" && (selectedTexture?.status === Image.Ready
        || preview.status === Image.Ready)
    readonly property bool openingReady: {
        if (!Wallpapers.resultsReady) return false;
        if (matches.length === 0) return true;
        if (matches.length === 1) return preview.status === Image.Ready;
        if (createdTextures !== preloadSlots) return false;
        const middle = Math.round(position);
        for (let entry = middle - sectors / 2; entry < middle + sectors / 2; entry++) {
            if (textureFor(entry)?.status !== Image.Ready) return false;
        }
        return true;
    }

    function textureFor(entry) {
        if (createdTextures !== preloadSlots) return null;
        const item = textures.itemAt(wrap(entry, preloadSlots));
        return item?.entry === entry ? item : null;
    }

    function openWhenReady() {
        if (opened && !shown && openingReady) {
            shown = true;
            forceActiveFocus();
        }
    }

    function resetPicker() {
        wallpaperFill.stop();
        handoffTimeout.stop();
        shown = false;
        pointerOrigin = Qt.point(-1, -1);
        controlHeld = false;
        inspecting = false;
        browsing = false;
        applyingPath = "";
        fillProgress = 0;
        backgroundReady = false;
        filter.text = "";
        rebase("");
    }

    function wrap(value, size) {
        return ((value % size) + size) % size;
    }

    function centerEntryAt(rotation) {
        const dx = width / 2 - pivot.x;
        const dy = height / 2 - pivot.y;
        const angle = Math.atan2(dx, dy);
        const middle = Math.round(rotation);
        const entry = Math.round(rotation + angle / pitch);
        return middle + wrap(entry - middle + sectors / 2, sectors) - sectors / 2;
    }

    function imageUrl(path) {
        return FileUtils.localFileUrl(path);
    }

    function refreshPaths() {
        const files = [];
        for (let i = 0; i < Wallpapers.wallpaperModel.count; i++) {
            const file = Wallpapers.wallpaperModel.get(i);
            if (!file.fileIsDir) files.push(file.filePath);
        }
        paths = files;
    }

    function skipFailedImages() {
        if (pendingFailures.size === 0 || applyingPath) return;
        const preferred = selectedPath;
        const previousIndex = selectedIndex;
        failedPaths = new Set([...failedPaths, ...pendingFailures]);
        pendingFailures.clear();
        if (!matches.includes(preferred)) {
            rebase(matches[Math.min(previousIndex, matches.length - 1)] ?? "");
        } else if (selectedPath !== preferred) {
            rebase(preferred);
        }
    }

    function rebase(preferred) {
        trackpadOffset = 0;
        const index = matches.indexOf(FileUtils.trimFileProtocol(preferred));
        selection = Math.max(0, index) - (matches.length > 1 ? centerEntryAt(0) : 0);
        position = selection;
        velocity = 0;
    }

    function move(delta) {
        if (opened && !applyingPath && matches.length > 1) {
            trackpadOffset = 0;
            selection += delta;
        }
    }

    function scrollPixels(pixels) {
        const next = destination - pixels / 76;
        selection = Math.round(next);
        trackpadOffset = next - selection;
        snapTimer.restart();
    }

    function apply() {
        if (!opened || applyingPath || !canApply) return;

        // Keep the selected texture and its screen coordinates throughout the reveal.
        applyingAngle = (selectedEntry - position) * pitch;
        applyingPath = selectedPath;
        velocity = 0;
        backgroundReady = !monitorName || (Wallpapers.confirmedPath || Config.options.background.wallpaperPath) === applyingPath;
        Wallpapers.apply(applyingPath, Appearance.m3colors.darkmode, monitorName);
        wallpaperFill.start();
        finishApply();
    }

    function finishApply() {
        if (!applyingPath || fillProgress < 1) return;
        if (!backgroundReady) {
            handoffTimeout.start();
            return;
        }
        handoffTimeout.stop();
        if (Config.options.wallpaperSelector.closeAfterSelection) {
            GlobalStates.wallpaperSelectorOpen = false;
        } else {
            inspecting = true;
            applyingPath = "";
            fillProgress = 0;
        }
    }

    function browse() {
        const alreadyClosed = reveal === 0;
        browsing = true;
        if (alreadyClosed) browseRequested();
    }

    function sliceBounds(angle) {
        const screenLeft = -pivot.x;
        const screenRight = width - pivot.x;
        const top = -pivot.y;
        const bottom = height - pivot.y;
        let left = 0, right = 0, minY = 0, maxY = 0;
        for (const edge of [angle - pitch / 2, angle + pitch / 2]) {
            const dx = Math.sin(edge);
            const dy = Math.cos(edge);
            const distance = Math.min(
                (dx >= 0 ? screenRight : -screenLeft) / Math.abs(dx),
                (dy >= 0 ? bottom : -top) / Math.abs(dy));
            const x = dx * distance;
            const y = dy * distance;
            left = Math.min(left, x);
            right = Math.max(right, x);
            minY = Math.min(minY, y);
            maxY = Math.max(maxY, y);
        }
        for (const x of [screenLeft, screenRight]) {
            for (const y of [top, bottom]) {
                const difference = Math.atan2(x, y) - angle;
                if (Math.cos(difference) >= Math.cos(pitch / 2)) {
                    left = Math.min(left, x);
                    right = Math.max(right, x);
                    minY = Math.min(minY, y);
                    maxY = Math.max(maxY, y);
                }
            }
        }
        const x = Math.max(0, Math.floor(pivot.x + left));
        const y = Math.max(0, Math.floor(pivot.y + minY));
        return Qt.rect(x, y, Math.ceil(pivot.x + right) - x, Math.ceil(pivot.y + maxY) - y);
    }

    function flowerPath(size) {
        const center = size / 2;
        const lobes = 10;
        function point(angle, radius) {
            return (center + Math.cos(angle) * radius) + " " + (center + Math.sin(angle) * radius);
        }
        let path = "M " + point(-Math.PI / 2, center - 5);
        for (let i = 0; i < lobes; i++) {
            const start = 2 * Math.PI * i / lobes - Math.PI / 2;
            path += " Q " + point(start + Math.PI / lobes, center + 2)
                + " " + point(start + 2 * Math.PI / lobes, center - 5);
        }
        return path + " Z";
    }

    onDestinationChanged: {
        if (!animate || !shown) {
            position = destination;
            velocity = 0;
        }
    }

    FrameAnimation {
        running: root.animate && root.shown && !root.applyingPath && (Math.abs(root.destination - root.position) > 0.0001 || root.velocity !== 0)
        onTriggered: {
            const gap = root.position - root.destination;
            if (Math.abs(gap) < 0.0008 && Math.abs(root.velocity) < 0.012) {
                root.position = root.destination;
                root.velocity = 0;
                return;
            }
            // Keep velocity across wheel events and key repeats so the fan never restarts its easing.
            const dt = Math.min(frameTime, 0.05);
            const rate = 21;
            const decay = Math.exp(-rate * dt);
            const slope = root.velocity + rate * gap;
            root.position = root.destination + (gap + slope * dt) * decay;
            root.velocity = (root.velocity - rate * slope * dt) * decay;
        }
    }

    Timer {
        id: snapTimer
        interval: 90
        onTriggered: root.trackpadOffset = 0
    }

    Behavior on reveal {
        SequentialAnimation {
            PauseAnimation {
                duration: root.animate && root.opened && !root.browsing ? 55 : 0
            }
            NumberAnimation {
                duration: root.animate && !root.applyingPath
                    ? (root.opened && !root.browsing ? 400 : root.closeDuration) : 0
                easing.type: root.opened && !root.browsing ? Easing.OutCubic : Easing.InOutCubic
            }
        }
    }
    Behavior on counterLead {
        NumberAnimation { duration: root.animate ? 145 : 0; easing.type: Easing.OutCubic }
    }
    NumberAnimation {
        id: wallpaperFill
        target: root
        property: "fillProgress"
        from: 0
        to: 1
        duration: root.animate ? 440 : 0
        easing.type: Easing.InOutCubic
        onFinished: root.finishApply()
    }
    Timer {
        id: handoffTimeout
        interval: 900
        onTriggered: {
            root.backgroundReady = true;
            root.finishApply();
        }
    }

    onOpeningReadyChanged: openWhenReady()
    onOpenedChanged: {
        if (opened) openWhenReady();
        else if (reveal === 0) Qt.callLater(() => { if (!opened) resetPicker(); });
    }
    onRevealChanged: {
        if (reveal !== 0) return;
        if (browsing && opened) browseRequested();
        else if (!opened) Qt.callLater(() => { if (!opened) resetPicker(); });
    }

    Component.onCompleted: {
        refreshPaths();
        openWhenReady();
    }

    Connections {
        target: Wallpapers
        function onResultsUpdated() {
            if (root.applyingPath) return;
            const preferred = root.opened ? root.selectedPath : "";
            root.refreshPaths();
            root.rebase(preferred);
        }
        function onChanged() {
            if (root.opened && !root.applyingPath && Config.options.wallpaperSelector.closeAfterSelection)
                GlobalStates.wallpaperSelectorOpen = false;
        }
        function onPickerWallpaperReady(screenName, path) {
            if (screenName === root.monitorName && path === root.applyingPath) {
                root.backgroundReady = true;
                root.finishApply();
            }
        }
    }

    Keys.onPressed: event => {
        if (root.applyingPath) {
            event.accepted = true;
            return;
        }
        switch (event.key) {
        case Qt.Key_Control: root.controlHeld = true; break;
        case Qt.Key_Left:
        case Qt.Key_Up: root.move(-1); break;
        case Qt.Key_Right:
        case Qt.Key_Down: root.move(1); break;
        case Qt.Key_Return:
        case Qt.Key_Enter: root.apply(); break;
        case Qt.Key_Escape:
            if (root.inspecting) root.inspecting = false;
            else GlobalStates.wallpaperSelectorOpen = false;
            break;
        case Qt.Key_Space:
            if (root.selectedPath && !event.isAutoRepeat) root.inspecting = !root.inspecting;
            break;
        case Qt.Key_F:
            if (!(event.modifiers & Qt.ControlModifier)) return;
            root.inspecting = false;
            filter.forceActiveFocus();
            break;
        default: return;
        }
        event.accepted = true;
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Control) {
            root.controlHeld = false;
            event.accepted = true;
        }
    }
    onActiveFocusChanged: if (!activeFocus) controlHeld = false

    Item {
        anchors.fill: parent

        Image {
            id: preview
            anchors.fill: parent
            visible: false
            asynchronous: true
            source: root.inspecting || root.matches.length === 1 ? root.imageUrl(root.selectedPath) : ""
            onStatusChanged: {
                if (status === Image.Error && root.matches.length === 1) {
                    root.pendingFailures.add(root.selectedPath);
                    Qt.callLater(root.skipFailedImages);
                }
            }
            sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
            fillMode: Image.PreserveAspectCrop
        }

        FanSlice {
            anchors.fill: parent
            fallbackColor: root.surface
            wallpaper: preview.status === Image.Ready ? preview : root.selectedTexture ?? preview
            viewport: root.viewport
            pivot: root.pivot
            revealRadius: root.revealRadius
            opacity: root.inspecting || root.matches.length < 2 ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: root.animate ? 150 : 0; easing.type: Easing.OutQuad }
            }
        }

        Item {
            anchors.fill: parent
            opacity: root.inspecting || root.matches.length < 2 ? 0 : 1
            visible: opacity > 0
            Behavior on opacity {
                NumberAnimation { duration: root.animate ? 180 : 0; easing.type: Easing.OutQuad }
            }

            Repeater {
                id: textures
                model: root.preloadSlots
                onItemAdded: root.createdTextures++
                onItemRemoved: root.createdTextures--
                delegate: Image {
                    id: texture
                    required property int index
                    readonly property int middle: Math.round(root.position)
                    readonly property int entry: middle + root.wrap(index - middle + root.preloadSlots / 2, root.preloadSlots) - root.preloadSlots / 2
                    readonly property string path: root.matches.length > 1
                        ? root.matches[root.wrap(entry, root.matches.length)] : ""

                    width: root.width
                    height: root.height
                    visible: false
                    asynchronous: true
                    source: root.imageUrl(path)
                    onStatusChanged: {
                        if (status === Image.Error && path) {
                            root.pendingFailures.add(path);
                            Qt.callLater(root.skipFailedImages);
                        }
                    }
                    sourceSize: Qt.size(1440, 1000)
                    fillMode: Image.PreserveAspectCrop
                }
            }

            Repeater {
                model: root.sectors
                delegate: FanSlice {
                    id: wedge
                    required property int index
                    readonly property int middle: Math.round(root.position)
                    // Recycle the farthest spoke as it passes behind the counter.
                    readonly property int entry: middle + root.wrap(index - middle + root.sectors / 2, root.sectors) - root.sectors / 2
                    readonly property rect bounds: root.sliceBounds(angle)

                    x: bounds.x
                    y: bounds.y
                    width: bounds.width
                    height: bounds.height
                    fallbackColor: root.surface
                    wallpaper: root.textureFor(entry) ?? preview
                    viewport: root.viewport
                    pivot: root.pivot
                    revealRadius: root.revealRadius
                    angle: (entry - root.position) * root.pitch
                    halfSector: root.pitch / 2

                }
            }
        }

        FanSlice {
            anchors.fill: parent
            wallpaper: preview.status === Image.Ready ? preview : root.selectedTexture ?? preview
            fallbackColor: root.surface
            viewport: root.viewport
            pivot: root.pivot
            revealRadius: root.applyingPath && root.opened ? root.revealRadius : 0
            angle: root.applyingAngle
            halfSector: root.inspecting || root.matches.length === 1 ? Math.PI
                : root.pitch / 2 + (Math.PI - root.pitch / 2) * root.fillProgress
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.opened && !root.browsing && !root.applyingPath
            hoverEnabled: true
            onPositionChanged: event => {
                if (!pressed && !root.inspecting && (root.controlHeld || (event.modifiers & Qt.ControlModifier)))
                    root.pointerOrigin = Qt.point(event.x, event.y);
            }
            onWheel: event => {
                if (root.matches.length < 2) return;
                const pixels = event.pixelDelta.y || event.pixelDelta.x;
                if (pixels) {
                    root.scrollPixels(pixels);
                } else {
                    const delta = event.angleDelta.y || event.angleDelta.x;
                    if (root.scrollRemainder * delta < 0) root.scrollRemainder = 0;
                    root.scrollRemainder += delta;
                    const steps = Math.trunc(root.scrollRemainder / 120);
                    if (steps) {
                        root.move(-steps);
                        root.scrollRemainder -= steps * 120;
                    }
                }
                event.accepted = true;
            }
            onReleased: event => {
                if (!containsMouse) return;
                root.forceActiveFocus();
                if (root.inspecting) {
                    root.inspecting = false;
                } else if (root.matches.length > 1) {
                    // Pressing holds the origin so dragging across a wedge can still select it.
                    const dx = event.x - root.pivot.x;
                    const dy = event.y - root.pivot.y;
                    if (Math.hypot(dx, dy) > root.flowerSize / 2) {
                        const angle = Math.atan2(dx, dy);
                        root.move(Math.round(root.position + angle / root.pitch) - root.centerEntryAt(0) - root.selection);
                    }
                }
            }
        }

        Item {
            id: counter
            x: root.pivot.x - width / 2
            y: root.pivot.y - height / 2
            width: root.flowerSize
            height: width
            opacity: (!root.inspecting || !root.opened || root.browsing)
                ? Math.max(root.counterLead, Math.min(1, root.reveal * 5)) * (1 - root.fillProgress) : 0
            scale: 0.6 + 0.4 * opacity
            visible: opacity > 0

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Appearance.colors.colOnPrimaryContainer
                    strokeWidth: 1.5
                    joinStyle: ShapePath.RoundJoin
                    fillColor: Appearance.colors.colPrimaryContainer
                    PathSvg { path: root.flowerPath(counter.width) }
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: -2

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.family: Appearance.font.family.main
                    font.pixelSize: 21
                    font.bold: true
                    color: Appearance.colors.colOnPrimaryContainer
                    text: root.selectedIndex < 0 ? "–" : root.selectedIndex + 1
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.family: Appearance.font.family.main
                    font.pixelSize: 10
                    color: Appearance.colors.colOnPrimaryContainer
                    text: "/ " + root.matches.length
                }
            }
        }

        Label {
            anchors.centerIn: parent
            visible: opacity > 0 && (!root.selectedPath || preview.status === Image.Error
                || root.selectedTexture?.status === Image.Error)
            opacity: Math.max(0, (root.reveal - 0.6) / 0.4)
            color: root.foreground
            font.family: Appearance.font.family.main
            padding: 12
            background: Rectangle { radius: 12; color: root.surface }
            text: root.selectedPath ? Translation.tr("Could not load this wallpaper")
                : filter.text ? Translation.tr("No matching wallpapers") : Translation.tr("No wallpapers in this folder")
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            width: Math.min(parent.width - 24, 660)
            height: tools.height + 12
            radius: height / 2
            color: root.surface
            border.color: Appearance.colors.colLayer0Border
            opacity: Math.max(0, (root.reveal - 0.65) / 0.35) * (1 - root.fillProgress)
            visible: opacity > 0
            enabled: root.opened && !root.browsing && !root.applyingPath
            transform: Translate { y: 10 * (1 - tools.parent.opacity) }

            RowLayout {
                id: tools
                width: parent.width - 16
                anchors.centerIn: parent
                spacing: 5

                TextField {
                    id: filter
                    visible: !root.inspecting && parent.width >= 420
                    Layout.preferredWidth: 134
                    implicitHeight: 32
                    font.family: Appearance.font.family.main
                    color: root.foreground
                    placeholderText: Translation.tr("Filter wallpapers")
                    placeholderTextColor: Appearance.colors.colSubtext
                    selectByMouse: true
                    background: Rectangle {
                        radius: height / 2
                        color: Appearance.colors.colLayer2
                        border.color: filter.activeFocus ? Appearance.colors.colPrimary : "transparent"
                    }
                    onTextEdited: {
                        root.rebase("");
                    }
                    onAccepted: root.apply()
                    Keys.onUpPressed: root.move(-1)
                    Keys.onDownPressed: root.move(1)
                }

                Label {
                    Layout.fillWidth: true
                    elide: Text.ElideMiddle
                    color: root.foreground
                    font.family: Appearance.font.family.main
                    text: FileUtils.fileNameForPath(root.selectedPath)
                }

                PickerButton {
                    text: root.inspecting ? Translation.tr("Back to fan") : Translation.tr("Preview")
                    enabled: root.canApply
                    onClicked: {
                        root.inspecting = !root.inspecting;
                        root.forceActiveFocus();
                    }
                }
                PickerButton {
                    text: Translation.tr("Browse")
                    onClicked: root.browse()
                }
                PickerButton {
                    primary: true
                    text: Translation.tr("Apply")
                    enabled: root.canApply
                    onClicked: root.apply()
                }
                PickerButton {
                    text: "×"
                    Accessible.name: Translation.tr("Close wallpaper picker")
                    onClicked: GlobalStates.wallpaperSelectorOpen = false
                }
            }
        }
    }

    component PickerButton: Button {
        id: button
        property bool primary: false
        implicitHeight: 32
        leftPadding: 10
        rightPadding: 10
        hoverEnabled: true
        font.family: Appearance.font.family.main
        contentItem: Label {
            text: button.text
            font: button.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            opacity: button.enabled ? 1 : 0.5
            color: button.primary ? Appearance.colors.colOnPrimary : root.foreground
        }
        background: Rectangle {
            radius: height / 2
            color: button.primary ? Appearance.colors.colPrimary
                : button.hovered || button.down ? Appearance.colors.colLayer2 : "transparent"
            border.color: button.visualFocus ? root.foreground : "transparent"
        }
    }
}

pragma ComponentBehavior: Bound
import qs
import qs.modules.common
import qs.modules.common.utils
import qs.modules.ii.overview
import qs.services
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Scope {
    id: root

    function dismiss() {
        GlobalStates.regionSelectorOpen = false
    }

    property var action: RegionSelection.SnipAction.Copy
    property var selectionMode: RegionSelection.SelectionMode.RectCorners
    // Bumped on every open so grim starts before (or while) the overlay tree
    // is created, instead of waiting for RegionSelection to finish loading.
    property int captureToken: 0

    function beginCapture() {
        // Before the selector takes focus: focus-grabbed overlays (cheatsheet,
        // popups) close right after, but they are still in the screenshot.
        ShellRegions.freeze()
        root.captureToken += 1
    }

    function openSelector() {
        GlobalStates.screenshotOverlayOpen = false;
        root.beginCapture()
        GlobalStates.regionSelectorOpen = true
    }

    Variants {
        model: Quickshell.screens

        delegate: Scope {
            id: monitorScope
            required property var modelData

            readonly property HyprlandMonitor monitor: Hyprland.monitorFor(monitorScope.modelData)
            property bool monitorIsFocused: (Hyprland.focusedMonitor?.id == monitor?.id)
            readonly property bool monitorWantsSelector: !Config.options.regionSelector.showOnlyOnFocusedMonitor || monitorIsFocused
            // Keep the overlay tree after the first open so later screenshots
            // only wait on grim, not on rebuilding ~2k lines of QML.
            property bool stickyLoaded: false

            TempScreenshotProcess {
                id: captureProc
                running: false
                screen: monitorScope.modelData
                screenshotDir: Directories.screenshotTemp
                format: "ppm"
                screenshotPath: `${Directories.screenshotTemp}/image-${monitorScope.modelData.name}.ppm`
            }

            Connections {
                target: root
                function onCaptureTokenChanged() {
                    if (!monitorScope.monitorWantsSelector)
                        return
                    captureProc.recapture(root.captureToken)
                }
            }

            Loader {
                id: regionSelectorLoader
                active: (GlobalStates.regionSelectorOpen && monitorScope.monitorWantsSelector) || monitorScope.stickyLoaded
                asynchronous: !GlobalStates.regionSelectorOpen
                onLoaded: monitorScope.stickyLoaded = true

                sourceComponent: RegionSelection {
                    screen: monitorScope.modelData
                    screenshotPath: captureProc.screenshotPath
                    captureReady: captureProc.completed && captureProc.startedToken === root.captureToken
                    captureToken: root.captureToken
                    onDismiss: root.dismiss()
                    action: root.action
                    selectionMode: root.selectionMode
                }
            }
        }
    }

    function screenshot() {
        root.action = RegionSelection.SnipAction.Copy
        root.selectionMode = RegionSelection.SelectionMode.RectCorners
        root.openSelector()
    }

    function search() {
        root.action = RegionSelection.SnipAction.Search
        if (Config.options.search.imageSearch.useCircleSelection) {
            root.selectionMode = RegionSelection.SelectionMode.Circle
        } else {
            root.selectionMode = RegionSelection.SelectionMode.RectCorners
        }
        root.openSelector()
    }

    function ocr() {
        root.action = RegionSelection.SnipAction.CharRecognition
        root.selectionMode = RegionSelection.SelectionMode.RectCorners
        root.openSelector()
    }

    function qr() {
        root.action = RegionSelection.SnipAction.QrCode
        root.selectionMode = RegionSelection.SelectionMode.RectCorners
        root.openSelector()
    }

    function record() {
        root.recordDirect();
    }

    function recordWithSound() {
        root.recordWithSoundDirect();
    }

    function recordDirect() {
        root.action = RegionSelection.SnipAction.Record
        root.selectionMode = RegionSelection.SelectionMode.RectCorners
        root.openSelector()
    }

    function recordWithSoundDirect() {
        root.action = RegionSelection.SnipAction.RecordWithSound
        root.selectionMode = RegionSelection.SelectionMode.RectCorners
        root.openSelector()
    }

    function edit() {
        root.action = RegionSelection.SnipAction.Edit
        root.selectionMode = RegionSelection.SelectionMode.RectCorners
        root.openSelector()
    }

    property bool historyOpen: false

    LazyLoader {
        active: root.historyOpen
        component: FloatingWindow {
            title: Translation.tr("Screenshots")
            implicitWidth: 760
            implicitHeight: 540
            color: Appearance.colors.colLayer0
            onVisibleChanged: if (!visible) root.historyOpen = false;
            ScreenshotsPanel {
                anchors.fill: parent
                onDismissRequested: root.historyOpen = false
            }
        }
    }

    IpcHandler {
        target: "region"

        function screenshot() {
            root.screenshot()
        }
        function history() { root.historyOpen = true }
        function edit() {
            root.edit()
        }
        function search() {
            root.search()
        }
        function ocr() {
            root.ocr()
        }
        function qr() { root.qr() }
        function record() {
            root.record()
        }
        function recordWithSound() {
            root.recordWithSound()
        }
        function recordDirect() {
            root.recordDirect()
        }
        function recordWithSoundDirect() {
            root.recordWithSoundDirect()
        }
    }

    CompositorGlobalShortcut {
        name: "regionScreenshot"
        description: "Takes a screenshot of the selected region"
        onPressed: root.screenshot()
    }
    CompositorGlobalShortcut {
        name: "regionSearch"
        description: "Searches the selected region"
        onPressed: root.search()
    }
    CompositorGlobalShortcut {
        name: "regionQr"
        description: "Scans a QR code in the selected region"
        onPressed: root.qr()
    }
    CompositorGlobalShortcut {
        name: "regionOcr"
        description: "Recognizes text in the selected region"
        onPressed: root.ocr()
    }
    CompositorGlobalShortcut {
        name: "regionRecord"
        description: "Records the selected region"
        onPressed: root.record()
    }
    CompositorGlobalShortcut {
        name: "regionRecordWithSound"
        description: "Records the selected region with sound"
        onPressed: root.recordWithSound()
    }
}

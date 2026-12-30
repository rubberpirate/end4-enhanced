import qs.modules.common
import qs.services
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
pragma Singleton
pragma ComponentBehavior: Bound

Singleton {
    id: root
    signal requestBluetoothDialog()
    signal phoneLockRequested()
    signal phonePageRequested()
    signal remoteUnlockFinished(bool ok, string code)
    signal closeCheatsheet()
    readonly property var _discordClasses: ["discord", "discordcanary", "discordptb", "vesktop", "webcord"]
    property bool fileDragActive: false
    readonly property string effectiveLeftMonitor: WM.focusedMonitor?.name ?? ""
    readonly property string effectiveRightMonitor: effectiveLeftMonitor
    readonly property real animatedLeftSidebarWidth: sidebarLeftOpen ? Appearance.sizes.sidebarWidth : 0
    readonly property real animatedRightSidebarWidth: sidebarRightOpen ? Appearance.sizes.sidebarWidth : 0

    function horizontalBarVisibleHeightFor(screenName): real {
        return root.barOpen && !Config.options.bar.vertical ? Appearance.sizes.barHeight : 0;
    }
    function verticalBarVisibleWidthFor(screenName): real {
        return root.barOpen && Config.options.bar.vertical ? Appearance.sizes.verticalBarWidth : 0;
    }
    function openSettingsPage(pageId, subPage): void {
        root.openSettingsAt(pageId, subPage === "devices/IiToolsConfig.qml" ? "iiTools" : "");
    }
    function toggleAppDrawer(): void { root.toggleAppLauncher(); }
    function toggleOverview(): void { root.overviewOpen = !root.overviewOpen; }

    property url phoneRequestSubPage: ""
    property var activeLockContext: null
    property bool phoneFilePopupOpen: false
    property bool localSendPopupOpen: false
    property var localSendPopupTransfer: null
    readonly property bool policiesPanelOpen: sidebarLeftOpen
    readonly property bool dashboardPanelOpen: sidebarRightOpen
    property bool phoneCameraRunning: false
    property bool phoneMicRunning: false
    property rect policiesPointerHole: Qt.rect(0, 0, 0, 0)
    readonly property bool policiesPointerHoleActive: policiesPointerHole.width > 0
    property int policiesHoldOpen: 0
    property string policiesSurfaceNamespace: ""
    property string policiesSurfaceScreen: ""

    function openLeftSidebar(): void { root.sidebarLeftOpen = true }
    function openPhonePage(page): void {
        root.phoneRequestSubPage = Qt.resolvedUrl("modules/ii/sidebarPolicies/phone/" + page + ".qml");
        root.openLeftSidebar();
        root.phonePageRequested();
    }
    function openPhoneMirror(): void { root.openPhonePage("PhoneMirrorPage") }
    function openPhoneKeyboard(): void { root.openPhonePage("PhoneKeyboardPage") }

    property bool barOpen: true
    property bool barStyleEditorOpen: false
    property bool crosshairOpen: false
    property bool equalizerOpen: false
    property bool sidebarLeftOpen: false
    property bool sidebarRightOpen: false
    property bool mediaControlsOpen: false
    property bool osdBrightnessOpen: false
    property bool settingsOpen: false
    property bool osdVolumeOpen: false
    property bool oskOpen: false
    property bool overlayOpen: false
    property bool overviewOpen: false
    property bool launcherOpen: false
    readonly property bool groupedLauncher: Config.options.launcher.groupedSearch && !Config.options.launcher.useLegacy
    property bool launcherSearchOnly: false
    onGroupedLauncherChanged: root.closeAppLauncher()
    onLauncherOpenChanged: {
        if (!launcherOpen) return;
        if (Config.options.launcher.useLegacy) {
            launcherOpen = false;
            overviewOpen = true;
        } else overviewOpen = false;
    }
    onOverviewOpenChanged: {
        if (overviewOpen) launcherOpen = false;
        else launcherSearchOnly = false;
    }
    function openAppLauncher() {
        if (root.groupedLauncher) {
            launcherSearchOnly = true;
            overviewOpen = true;
        } else if (Config.options.launcher.useLegacy) overviewOpen = true;
        else launcherOpen = true;
    }
    function toggleAppLauncher() {
        if (root.groupedLauncher) {
            if (launcherSearchOnly && overviewOpen) overviewOpen = false;
            else root.openAppLauncher();
        } else if (Config.options.launcher.useLegacy) overviewOpen = !overviewOpen;
        else launcherOpen = !launcherOpen;
    }
    function closeAppLauncher() {
        launcherOpen = false;
        if (launcherSearchOnly || Config.options.launcher.useLegacy) overviewOpen = false;
    }
    readonly property bool legacyLauncher: Config.options.launcher.useLegacy
    onLegacyLauncherChanged: {
        launcherOpen = false;
        overviewOpen = false;
    }
    property bool screenshotOverlayOpen: false
    property string screenshotOverlayImagePath: ""
    property string screenshotOverlayMonitor: ""
    property real screenshotOverlayRegionX: 0
    property real screenshotOverlayRegionY: 0
    property real screenshotOverlayRegionW: 0
    property real screenshotOverlayRegionH: 0
    property bool regionSelectorOpen: false
    property bool searchOpen: false
    property bool screenLocked: false
    property bool screenLockContainsCharacters: false
    property bool screenUnlockFailed: false
    property bool screenTranslatorOpen: false
    property bool sessionOpen: false
    property bool superDown: false
    property bool superReleaseMightTrigger: true
    property bool wallpaperSelectorOpen: false
    property bool workspaceShowNumbers: false
    property bool phoneSettingsRequested: false
    property var settingsTarget: null

    function openSettingsAt(pageId, label, section, subsection) {
        root.phoneSettingsRequested = pageId === "devicesPhone";
        root.settingsOpen = true;
        Qt.callLater(() => {
            root.settingsTarget = { page: pageId, label: label ?? "", section: section ?? "", subsection: subsection ?? "" };
        });
    }
    property Item currentPageInstance: null
    property list<real> visualizerPoints: []
    property bool desktopWidgetKeyboardFocus: false
    property bool desktopMenuOpen: false
    property var desktopMenuScreen: null
    property real desktopMenuX: 0
    property real desktopMenuY: 0
    property string wallpaperSelectorTarget: "wallpaper"
    property bool dropShelfOpen: false
    property real dropShelfX: 0
    property real dropShelfY: 0
    property string osdIndicatorType: "volume"
    property bool barCenterOnly: false
    property int dashboardPage: 0
    property string dashboardGroup: ""
    property var frameHover: ({})
    function setFrameHover(screenName, side, hovered) {
        const key = `${screenName}:${side}`;
        if ((root.frameHover[key] ?? false) === hovered) return;
        const next = Object.assign({}, root.frameHover);
        next[key] = hovered;
        root.frameHover = next;
    }
    function isFrameHovered(screenName, side) {
        return root.frameHover[`${screenName}:${side}`] ?? false;
    }
    property bool diSessionOpen: false
    property bool startupLockPending: true

    Timer {
        interval: 3000
        running: true
        onTriggered: root.startupLockPending = false
    }

    readonly property bool dynamicIslandEnabled: Config.options.bar.layouts.leftLayout.includes("dynamicIsland")
        || Config.options.bar.layouts.middleLayout.includes("dynamicIsland")
        || Config.options.bar.layouts.rightLayout.includes("dynamicIsland")
    readonly property bool osdUsesOverlay: !dynamicIslandEnabled
        || WM.fullscreenOnMonitor(WM.focusedMonitor?.name)

    signal centeredWallpaperThumpRequested()

    // Shared by desktop (Background) and lock screen (LockSurface) scroll-to-cycle
    readonly property var centeredShapeOptions: [
        "Circle", "Square", "Slanted", "Arch", "Arrow", "SemiCircle", "Oval", "Pill",
        "Triangle", "Diamond", "ClamShell", "Pentagon", "Gem", "Sunny", "VerySunny",
        "Cookie4Sided", "Cookie6Sided", "Cookie7Sided", "Cookie9Sided", "Cookie12Sided",
        "Ghostish", "Clover4Leaf", "Clover8Leaf", "Burst", "SoftBurst", "Flower",
        "Puffy", "PuffyDiamond", "PixelCircle", "Bun", "Heart"
    ]
    function cycleCenteredWallpaperShape(direction) {
        const opts = root.centeredShapeOptions
        const i = opts.indexOf(Config.options.background.centeredWallpaperShape)
        Config.options.background.centeredWallpaperShape = opts[(i + direction + opts.length) % opts.length]
    }

    readonly property var hotCornerOptions: [
        { displayName: Translation.tr("None"),                  value: "none" },
        { displayName: Translation.tr("Left Sidebar"),           value: "sidebarLeftOpen" },
        { displayName: Translation.tr("Right Sidebar"),          value: "sidebarRightOpen" },
        { displayName: Translation.tr("Overview Launcher"),               value: "overviewOpen" },
        { displayName: Translation.tr("App Launcher"),            value: "launcherOpen" },
        { displayName: Translation.tr("Wallpaper Selector"),     value: "wallpaperSelectorOpen" },
        { displayName: Translation.tr("Media Controls"),         value: "mediaControlsOpen" },
        { displayName: Translation.tr("Overlay"),                value: "overlayOpen" },
        { displayName: Translation.tr("ScreenShot Region"),        value: "regionSelectorOpen" },
        { displayName: Translation.tr("Screen Translator"),      value: "screenTranslatorOpen" },
        { displayName: Translation.tr("On-screen Keyboard"),     value: "oskOpen" },
        { displayName: Translation.tr("Session Menu"),           value: "sessionOpen" },
        { displayName: Translation.tr("Equalizer"),           value: "equalizerOpen" }
    ]

    function toggleState(name) {
        if (!name || name === "none") return;
        root[name] = !root[name];
    }
    
    onSidebarRightOpenChanged: {
        if (GlobalStates.sidebarRightOpen) {
            Notifications.timeoutAll();
            Notifications.markAllRead();
        }
    }

    Timer {
        id: barRefreshTimer
        interval: 200
        repeat: false
        onTriggered: {
            root.barOpen = true
        }
    }

    function refreshBar() {
        if (!root.barOpen) return;
        root.barOpen = false
        barRefreshTimer.restart()
    }

    CompositorGlobalShortcut {
        name: "workspaceNumber"
        description: "Hold to show workspace numbers, release to show icons"
        onPressed: { root.superDown = true }
        onReleased: { root.superDown = false }
    }

    IpcHandler {
        target: "background"
        function toggleCenteredWallpaper(): void {
            Config.options.background.centeredWallpaper = !Config.options.background.centeredWallpaper
        }
    }

     CompositorGlobalShortcut {
        name: "centeredWallpaperToggle"
        description: "Toggles centered wallpaper"
        onPressed: {
            Config.options.background.centeredWallpaper = !Config.options.background.centeredWallpaper
        }
    }
}

import QtQuick
import Quickshell

import qs
import qs.modules.common
import qs.modules.ii.background
import qs.modules.ii.bar
import qs.modules.ii.lock
import qs.modules.ii.notificationPopup
import qs.modules.ii.polkit
import qs.modules.ii.screenCorners
import qs.modules.ii.verticalBar
import qs.modules.ii.frame

Scope {
    id: root

    property bool secondaryPanelsReady: false

    PanelLoader { component: Lock {} }
    PanelLoader { extraCondition: !Config.options.bar.vertical; component: Bar {} }
    PanelLoader { extraCondition: Config.options.bar.vertical; component: VerticalBar {} }
    PanelLoader { component: Background {} }
    PanelLoader { component: NotificationPopup {} }
    PanelLoader { component: Polkit {} }
    PanelLoader { component: ScreenCorners {} }
    PanelLoader { component: NiriBackdrop {} }
    PanelLoader { component: ScreenFrame {} }

    Timer {
        // Give the bar and wallpaper time to submit their first frames.
        interval: 250
        running: !GlobalStates.startupLockPending
        onTriggered: root.secondaryPanelsReady = true
    }

    LazyLoader {
        source: root.secondaryPanelsReady ? "SecondaryPanels.qml" : ""
        activeAsync: root.secondaryPanelsReady
    }
}

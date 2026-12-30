import QtQuick
import Quickshell

import qs
import qs.modules.common
import qs.modules.ii.dock
import qs.modules.ii.equalizer
import qs.modules.ii.mediaControls
import qs.modules.ii.onScreenDisplay
import qs.modules.ii.onScreenKeyboard
import qs.modules.ii.overview
import qs.modules.ii.cheatsheet
import qs.modules.ii.launcher
import qs.modules.ii.presenter
import qs.modules.ii.phoneCallPopup
import qs.modules.ii.phoneFilePopup
import qs.modules.ii.localSendPopup
import qs.modules.ii.settings
import qs.modules.ii.regionSelector
import qs.modules.ii.screenshotOverlay
import qs.modules.ii.screenTranslator
import qs.modules.ii.sessionScreen
import qs.modules.ii.sidebarLeft
import qs.modules.ii.sidebarRight
import qs.modules.ii.overlay
import qs.modules.ii.wallpaperSelector
import qs.modules.ii.desktopMenu
import qs.modules.ii.dropover

Scope {
    DeferredPanel { extraCondition: Config.options.dock.enable; component: Dock {} }
    DeferredPanel { component: EqualizerPopup {} }
    DeferredPanel { component: MediaControls {} }
    DeferredPanel { component: OnScreenDisplay {} }
    DeferredPanel { component: OnScreenKeyboard {} }
    DeferredPanel { component: Overlay {} }
    DeferredPanel { component: Overview {} }
    DeferredPanel { component: LauncherWindow {} }
    DeferredPanel { component: Cheatsheet {} }
    DeferredPanel { component: PresenterLaser {} }
    DeferredPanel { component: PhoneCallPopup {} }
    DeferredPanel { component: PhoneFilePopup {} }
    DeferredPanel { component: LocalSendPopup {} }
    DeferredPanel { component: RegionSelector {} }
    DeferredPanel { component: ScreenshotOverlay {} }
    DeferredPanel { component: ScreenTranslator {} }
    DeferredPanel { component: SessionScreen {} }
    DeferredPanel { component: SidebarLeft {} }
    DeferredPanel { component: SidebarRight {} }
    DeferredPanel { component: WallpaperSelector {} }
    DeferredPanel { component: Settings {} }
    DeferredPanel { component: DesktopMenu {} }
    DeferredPanel { extraCondition: GlobalStates.dropShelfOpen; component: DropShelfPanel {} }

    component DeferredPanel: LazyLoader {
        property bool extraCondition: true
        activeAsync: extraCondition
    }
}

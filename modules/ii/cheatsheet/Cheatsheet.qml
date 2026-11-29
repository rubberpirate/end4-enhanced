// Adapted from Immaterial Impulse; see THIRD_PARTY.md.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Scope {
    id: root
    property bool opened: false
    readonly property var window: loader.item

    Loader {
        id: loader
        active: root.opened
        sourceComponent: FloatingWindow {
            id: window
            title: Translation.tr("Cheatsheet")
            color: "transparent"
            property int currentTab: 0
            Component.onCompleted: currentTab = Math.max(0, Math.min(1, Persistent.states.cheatsheet.tabIndex))
            onCurrentTabChanged: Persistent.states.cheatsheet.tabIndex = currentTab
            implicitWidth: Math.min(1800, (screen?.width ?? 1440) - 64)
            implicitHeight: Math.min(960, (screen?.height ?? 900) - 96)
            minimumSize: Qt.size(implicitWidth, implicitHeight)
            maximumSize: minimumSize
            onVisibleChanged: if (!visible) root.opened = false

            Rectangle {
                anchors.fill: parent
                color: Appearance.colors.colLayer0
                radius: Appearance.rounding.verylarge
                border.width: 1
                border.color: Appearance.colors.colLayer0Border
                focus: true
                Keys.onEscapePressed: root.opened = false

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 20
                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }
                        Repeater {
                            model: [{name: Translation.tr("Keybinds"), icon: "keyboard"}, {name: Translation.tr("Typing test"), icon: "speed"}]
                            RippleButton {
                                id: tabButton
                                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                                required property int index
                                required property var modelData
                                implicitWidth: tabLabel.implicitWidth + 32
                                implicitHeight: 44
                                buttonRadius: 22
                                toggled: window.currentTab === index
                                onClicked: window.currentTab = index
                                contentItem: RowLayout {
                                    id: tabLabel
                                    spacing: 8
                                    MaterialSymbol { text: modelData.icon; iconSize: 20; color: tabButton.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer0 }
                                    CheatsheetText { text: modelData.name; color: tabButton.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer0 }
                                }
                            }
                        }
                        Item { Layout.fillWidth: true }
                        IconButton { buttonIcon: "close"; onClicked: root.opened = false }
                    }
                    StackLayout {
                        id: pages
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        currentIndex: window.currentTab
                        CheatsheetKeybinds {
                            maxContentWidth: pages.width
                            maxContentHeight: pages.height
                        }
                        CheatsheetTypingTest {
                            maxContentWidth: pages.width
                            maxContentHeight: pages.height
                            tabActive: window.currentTab === 1 && root.opened
                        }
                    }
                }
            }
        }
    }
    IpcHandler {
        target: "cheatsheet"
        function open(): void { root.opened = true; }
        function close(): void { root.opened = false; }
        function toggle(): void { root.opened = !root.opened; }
    }
    CompositorGlobalShortcut { name: "cheatsheetToggle"; description: "Toggle keybinds and typing test"; onPressed: root.opened = !root.opened }
    CompositorGlobalShortcut { name: "cheatsheetOpen"; description: "Open cheatsheet"; onPressed: root.opened = true }
    CompositorGlobalShortcut { name: "cheatsheetClose"; description: "Close cheatsheet"; onPressed: root.opened = false }
}

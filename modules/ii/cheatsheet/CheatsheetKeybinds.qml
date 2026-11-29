// Layout adapted from Immaterial Impulse; see THIRD_PARTY.md.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import "../../common/functions/cheatsheetLayout.js" as CheatsheetLayout

Item {
    id: root
    property real maxContentWidth: 1200
    property real maxContentHeight: 700
    readonly property var sectionIcons: ({general: "keyboard", utilities: "handyman", screen: "screenshot_monitor", media: "music_note", workspace: "workspaces", session: "power_settings_new", apps: "apps", window: "desktop_windows"})
    readonly property var sections: CheatsheetLayout.sections(HyprlandKeybinds.keybinds)
    readonly property int columnCount: Math.max(1, Math.min(4, Math.floor(maxContentWidth / 420)))
    readonly property var columns: CheatsheetLayout.balance(sections, columnCount)
    function chord(binding) {
        let keys = binding.mods.concat(binding.key ? [binding.key] : []);
        if (binding.dispatcher === "comment") {
            keys = binding.key.replace(/^bind\w*\s*=\s*/, "").replace(/,+$/, "").split(/\s*\+\s*|,\s*/).filter(Boolean);
        }
        const names = {"mouse:272": "LMB", "mouse:273": "RMB", "mouse:275": "MouseBack", "Return": "Enter", "Hash": "#", "XF86AudioPrev": "Prev Track", "XF86AudioNext": "Next Track", "XF86AudioPlay": "Play", "XF86AudioPause": "Pause", "XF86AudioMute": "Mute", "XF86AudioMicMute": "Mic Mute"};
        return keys.map(key => names[key] ?? key);
    }
    implicitWidth: maxContentWidth
    implicitHeight: maxContentHeight

    ScrollView {
        anchors.fill: parent
        clip: true
        contentWidth: columnsRow.implicitWidth
        contentHeight: columnsRow.implicitHeight
        Row {
            id: columnsRow
            spacing: 16
            Repeater {
                model: root.columns
                Column {
                    required property var modelData
                    spacing: 16
                    Repeater {
                        model: modelData
                        Rectangle {
                            id: card
                            required property var modelData
                            width: (root.maxContentWidth - (root.columnCount - 1) * 16) / root.columnCount
                            implicitHeight: section.implicitHeight + 28
                            color: Appearance.colors.colLayer1
                            radius: Appearance.rounding.normal
                            ColumnLayout {
                                id: section
                                x: 14; y: 14
                                width: card.width - 28
                                spacing: 10
                                RowLayout {
                                    MaterialShapeWrappedMaterialSymbol { text: root.sectionIcons[card.modelData.name.toLowerCase()] ?? "keyboard"; color: Appearance.colors.colPrimaryContainer; colSymbol: Appearance.colors.colOnPrimaryContainer; iconSize: 20; implicitWidth: 30; implicitHeight: 30 }
                                    CheatsheetText { text: card.modelData.name || Translation.tr("General"); font.pixelSize: 18; font.weight: Font.DemiBold }
                                }
                                Repeater {
                                    model: card.modelData.keybinds
                                    RowLayout {
                                        id: bindingRow
                                        required property var modelData
                                        Layout.fillWidth: true
                                        spacing: 12
                                        Row {
                                            id: chord
                                            spacing: 3
                                            Repeater {
                                                model: root.chord(bindingRow.modelData)
                                                Rectangle {
                                                    required property var modelData
                                                    implicitWidth: keyLabel.implicitWidth + 10
                                                    implicitHeight: 24
                                                    radius: 4
                                                    color: Appearance.colors.colSurfaceContainerHigh
                                                    border.width: 1
                                                    border.color: Appearance.colors.colOutlineVariant
                                                    CheatsheetText {
                                                        id: keyLabel
                                                        anchors.centerIn: parent
                                                        text: parent.modelData
                                                        font.family: CheatsheetStyle.monoFont
                                                        font.pixelSize: 13
                                                    }
                                                }
                                            }
                                        }
                                        CheatsheetText {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 100
                                            text: bindingRow.modelData.comment
                                            wrapMode: Text.Wrap
                                            font.pixelSize: 14
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

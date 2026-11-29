pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.ii.cheatsheet
import qs.modules.common.widgets
import qs.modules.common.functions

Row {
    id: root

    property var keys: ["Ctrl", "K"]
    property color surface: Appearance.colors.colSurfaceContainerHigh
    property color onSurface: Appearance.colors.colOnSurface
    property real pixelSize: Appearance.font.pixelSize.smallest

    spacing: 2

    readonly property color keyFace: ColorUtils.mix(root.surface, root.onSurface, 0.86)
    readonly property color keyText: root.onSurface

    Repeater {
        model: root.keys

        delegate: Rectangle {
            required property string modelData

            implicitWidth: Math.max(label.implicitHeight + 6, label.implicitWidth + 10)
            implicitHeight: label.implicitHeight + 6
            radius: Appearance.rounding.verysmall
            color: root.keyFace

            CheatsheetText {
                id: label
                anchors.centerIn: parent
                text: modelData
                font.pixelSize: root.pixelSize
                font.family: CheatsheetStyle.bodyFont
                font.weight: Font.Bold
                color: root.keyText
            }
        }
    }
}

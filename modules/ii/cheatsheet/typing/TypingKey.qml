import QtQuick
import qs.modules.common
import qs.modules.ii.cheatsheet

Rectangle {
    id: root

    property string key
    property real horizontalPadding: 6
    property real verticalPadding: 2
    property real borderWidth: 1
    property real extraBottomBorderWidth: 2
    property color borderColor: Appearance.colors.colOnLayer0
    property real borderRadius: 5
    property real pixelSize: Appearance.font.pixelSize.smaller
    property color keyColor: Appearance.m3colors.m3surfaceContainerLow
    property color textColor: Appearance.colors.colOnLayer0

    implicitWidth: keyFace.implicitWidth + borderWidth * 2
    implicitHeight: keyFace.implicitHeight + borderWidth * 2 + extraBottomBorderWidth
    radius: borderRadius
    color: borderColor

    Rectangle {
        id: keyFace

        implicitWidth: keyText.implicitWidth + horizontalPadding * 2
        implicitHeight: keyText.implicitHeight + verticalPadding * 2
        color: keyColor
        radius: borderRadius - borderWidth

        anchors {
            fill: parent
            topMargin: borderWidth
            leftMargin: borderWidth
            rightMargin: borderWidth
            bottomMargin: extraBottomBorderWidth + borderWidth
        }

        CheatsheetText {
            id: keyText

            anchors.centerIn: parent
            font.family: CheatsheetStyle.monoFont
            font.pixelSize: root.pixelSize
            color: root.textColor
            text: key
        }

    }

}

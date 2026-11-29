import QtQuick
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root
    configEntryName: "ducky"
    hoverEnabled: true

    property string sizeMode: root.configEntry.sizeMode ?? "2x2"
    readonly property bool horizontal: sizeMode === "1x4"
    readonly property string speechText: "Headache level: " + Math.round(ResourceUsage.memoryUsedPercentage * 100) + "% 🧠"

    implicitWidth: horizontal ? 380 : 260
    implicitHeight: horizontal ? 130 : 255

    Behavior on implicitWidth {
        NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
    }

    WidgetCard {
        id: bubbleTail
        widget: root
        shadowed: false
        solidColor: Appearance.colors.colLayer0
        tint: solidColor
        width: 14
        height: 14
        radius: 2
        rotation: 45
        x: root.horizontal ? bubble.x - width / 2 : bubble.x + bubble.width / 2 - width / 2
        y: root.horizontal ? bubble.y + bubble.height / 2 - height / 2 : bubble.y + bubble.height - height / 2
    }

    WidgetCard {
        id: bubble
        widget: root
        shadowed: false
        solidColor: Appearance.colors.colLayer0
        tint: solidColor
        width: speech.implicitWidth + 28
        height: speech.implicitHeight + 20
        radius: Appearance.rounding.normal
        x: root.horizontal ? root.width - width - 12 : (root.width - width) / 2
        y: root.horizontal ? (root.height - height) / 2 : 12

        StyledText {
            id: speech
            anchors.centerIn: parent
            text: root.speechText
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: Font.Medium
            color: Appearance.colors.colOnLayer0
        }
    }

    AnimatedImage {
        id: duck
        source: Qt.resolvedUrl("assets/psyduck.gif")
        width: root.horizontal ? 116 : 175
        height: width
        x: root.horizontal ? 0 : (root.width - width) / 2
        y: root.horizontal ? (root.height - height) / 2 : bubble.y + bubble.height + 12
        playing: root.visible
        fillMode: Image.PreserveAspectFit
        smooth: true
    }

    ResizeHandler {
        anchorItem: root
        hoverActive: root.containsMouse
        locked: Config.options.background.widgetsLocked
        currentWidth: root.width
        onResized: newValue => root.sizeMode = newValue > 330 ? "1x4" : "2x2"
        onResizeFinished: root.configEntry.sizeMode = root.sizeMode
    }
}

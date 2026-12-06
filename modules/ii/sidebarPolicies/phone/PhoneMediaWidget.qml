pragma ComponentBehavior: Bound
import QtQuick
import "."
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick.Layouts

/**
 * The dashboard's 4x2 media tile, pinned to the phone's media session.
 *
 * The KDE Connect daemon mirrors the phone's playback on the session bus as
 * `org.mpris.MediaPlayer2.kdeconnect` (or ii tools' `iitools_<app>`) and only publishes it while the phone
 * actually has media — the host uses that as the visibility gate. All metrics
 * mirror AndroidQuickPanel's grid (56px cell, 6px spacing) so the content
 * renders in its full 4x2 "wide" state exactly like in the dashboard.
 */
Item {
    id: root

    required property var player

    // Grid metrics mirrored from AndroidQuickPanel (desktop sidebar defaults).
    readonly property real cellSpacing: 6
    readonly property real baseCellHeight: 56
    readonly property real baseCellWidth: Math.max(1, (width - cellSpacing * 3) / 4)

    implicitHeight: baseCellHeight * 2 + cellSpacing

    opacity: 0.0
    scale: 0.98
    Component.onCompleted: {
        opacity = 1.0
        scale = 1.0
    }
    Behavior on opacity {
        NumberAnimation {
            duration: Appearance.animation.elementMoveEnter.duration
            easing.type: Appearance.animation.elementMoveEnter.type
            easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Appearance.animation.elementMoveEnter.duration
            easing.type: Easing.OutBack
            easing.overshoot: 1.2
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Appearance.rounding.large
        color: Appearance.colors.colLayer3

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            StyledText {
                Layout.fillWidth: true
                text: root.player.trackTitle ?? ""
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: root.player.trackArtist ?? ""
                elide: Text.ElideRight
                color: Appearance.colors.colSubtext
            }
            RowLayout {
                Repeater {
                    model: [
                        {icon: "skip_previous", enabled: root.player.canGoPrevious, run: () => root.player.previous()},
                        {icon: root.player.isPlaying ? "pause" : "play_arrow", enabled: root.player.canTogglePlaying, run: () => root.player.togglePlaying()},
                        {icon: "skip_next", enabled: root.player.canGoNext, run: () => root.player.next()}
                    ]
                    delegate: RippleButtonWithIcon {
                        required property var modelData
                        materialIcon: modelData.icon
                        mainText: ""
                        enabled: modelData.enabled ?? false
                        onClicked: modelData.run()
                    }
                }
            }
        }
    }

    // Media handoff: a phone app that gives the track's web page can continue it here.
    readonly property string pageUrl: IiLinkService.playerUrl(root.player)
    RippleButton {
        visible: root.pageUrl !== ""
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 8
        implicitWidth: 34
        implicitHeight: 34
        buttonRadius: Appearance.rounding.full
        colBackground: Appearance.colors.colSecondaryContainer
        colBackgroundHover: Appearance.colors.colSecondaryContainerHover
        colRipple: Appearance.colors.colSecondaryContainerActive
        onClicked: IiLinkService.continueOnPc(root.player)
        contentItem: MaterialSymbol {
            text: "computer"
            iconSize: 18
            color: Appearance.colors.colOnSecondaryContainer
        }
        StyledToolTip {
            text: Translation.tr("Continue on PC")
        }
    }
}

// Adapted launcher artwork integration; see README.md and LICENSE.
import QtQuick
import QtQuick.Effects
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    property string sourcePath: ""
    property var shape: MaterialShape.Shape.Circle

    MaterialShape {
        id: mask
        anchors.fill: parent
        shape: root.shape
        color: Appearance.m3colors.m3surfaceContainer
        layer.enabled: true
    }
    Image {
        id: picture
        anchors.fill: parent
        source: Launcher.imageSource(root.sourcePath)
        sourceSize: Qt.size(root.width * 2, root.height * 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: parent
        source: picture
        maskEnabled: true
        maskSource: mask
        visible: picture.status === Image.Ready
    }
}

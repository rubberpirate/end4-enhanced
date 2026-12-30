import QtQuick

ShaderEffect {
    id: root

    required property Image wallpaper
    required property vector2d viewport
    required property vector2d pivot
    required property real revealRadius
    required property color fallbackColor
    readonly property real imageReady: wallpaper.status === Image.Ready ? 1 : 0
    property real angle: 0
    property real halfSector: Math.PI

    readonly property vector2d quadOrigin: Qt.vector2d(x, y)
    readonly property vector2d quadSize: Qt.vector2d(width, height)
    readonly property vector2d imageScale: Qt.vector2d(
        viewport.x / Math.max(1, wallpaper.paintedWidth),
        viewport.y / Math.max(1, wallpaper.paintedHeight))

    // Qt keeps a shader cached by URL when Quickshell reloads. Bump the filename for uniform layout changes.
    fragmentShader: Qt.resolvedUrl("shaders/wallpaper-slice-v3.frag.qsb")
    visible: width > 0 && height > 0 && revealRadius > 0
}

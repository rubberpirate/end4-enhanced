import QtQuick
import Quickshell
pragma Singleton

Singleton {
    readonly property string bodyFont: Qt.fontFamilies().includes("Noto Sans") ? "Noto Sans" : "sans-serif"
    readonly property string monoFont: Qt.fontFamilies().includes("JetBrains Mono") ? "JetBrains Mono" : "monospace"
}

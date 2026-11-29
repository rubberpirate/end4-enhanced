import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

RowLayout {
    id: root

    property string rowIcon: ""
    property string title: ""
    property string description: ""
    property bool titleFillsWidth: true
    property bool titleElides: true
    property alias affordance: actions.data

    Layout.fillWidth: true
    spacing: 12

    MaterialSymbol {
        text: root.rowIcon
        iconSize: 20
    }

    ColumnLayout {
        Layout.fillWidth: true

        CheatsheetText {
            Layout.fillWidth: true
            text: root.title
            wrapMode: Text.Wrap
        }

        CheatsheetText {
            Layout.fillWidth: true
            visible: root.description.length > 0
            text: root.description
            wrapMode: Text.Wrap
            font.pixelSize: 12
            color: Appearance.colors.colSubtext
        }

    }

    RowLayout {
        id: actions
    }

}

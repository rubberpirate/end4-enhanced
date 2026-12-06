import QtQuick
import qs.modules.common
import qs.modules.common.functions

Canvas {
    id: root
    property color color: "#ffffff"
    property int dashLength: 6
    property int gapLength: 4
    property real radius: 0
    onRadiusChanged: requestPaint()
    onColorChanged: requestPaint()
    property int borderWidth: 1

    onDashLengthChanged: requestPaint()
    onGapLengthChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.save();
        ctx.strokeStyle = root.color;
        ctx.lineWidth = root.borderWidth;
        if (root.gapLength > 0) {
            ctx.setLineDash([root.dashLength, root.gapLength]); // Set dash pattern
        }
        const inset = root.borderWidth / 2;
        ctx.beginPath();
        ctx.roundedRect(inset, inset, width - 2 * inset, height - 2 * inset, root.radius, root.radius);
        ctx.stroke(); // Draw it
        ctx.restore();
    }
}

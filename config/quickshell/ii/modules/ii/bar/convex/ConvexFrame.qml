// SPDX-License-Identifier: GPL-3.0-only
// Geometry ported from minflair (https://github.com/t4lentles5/minflair), GPL-3.0.
import QtQuick
import QtQuick.Shapes
import qs.modules.common

// Desktop bezel: outer rectangle minus an inner rounded rectangle (OddEvenFill),
// i.e. the "convex" frame around the workspace. Ported from minflair's
// ConvexFrameBezel.qml (GPL-3.0), colors re-bound to ii's Appearance.
Item {
    id: root

    property color color: Appearance.colors.colLayer0Base
    property real bezelSize: 4
    property real innerRadius: 18

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: root.color
            fillRule: ShapePath.OddEvenFill

            PathSvg {
                path: {
                    let W = Math.round(root.width);
                    let H = Math.round(root.height);
                    let b = root.bezelSize;
                    let r = root.innerRadius;
                    let inX = b;
                    let inY = b;
                    let inW = W - 2 * b;
                    let inH = H - 2 * b;
                    if (W <= 0 || H <= 0 || inW <= 0 || inH <= 0)
                        return "";

                    let k = r * 0.552285;
                    let outer = `M 0 0 L ${W} 0 L ${W} ${H} L 0 ${H} Z `;
                    let inner = `M ${inX} ${inY + r} `
                        + `L ${inX} ${inY + inH - r} `
                        + `C ${inX} ${inY + inH - r + k}, ${inX + r - k} ${inY + inH}, ${inX + r} ${inY + inH} `
                        + `L ${inX + inW - r} ${inY + inH} `
                        + `C ${inX + inW - r + k} ${inY + inH}, ${inX + inW} ${inY + inH - r + k}, ${inX + inW} ${inY + inH - r} `
                        + `L ${inX + inW} ${inY + r} `
                        + `C ${inX + inW} ${inY + r - k}, ${inX + inW - r + k} ${inY}, ${inX + inW - r} ${inY} `
                        + `L ${inX + r} ${inY} `
                        + `C ${inX + r - k} ${inY}, ${inX} ${inY + r - k}, ${inX} ${inY + r} Z`;
                    return outer + inner;
                }
            }
        }
    }
}

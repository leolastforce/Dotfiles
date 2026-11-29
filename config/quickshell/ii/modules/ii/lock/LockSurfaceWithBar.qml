import QtQuick
import Quickshell
import qs.modules.common.panels.lock
import qs.modules.ii.lock
import qs.modules.ii.bar.convex

// Lock surface + a live copy of the convex bar pinned to the top.
// The bar has to be redrawn here because ii locks with ext-session-lock, and the
// compositor hides every layer-shell surface while a session lock is active.
Item {
    id: root

    required property LockContext context

    LockSurface {
        anchors.fill: parent
        context: root.context
    }

    ConvexBarStrip {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: 36
        barHeight: 36
        bezelSize: 4
        flareW: 26
        flareH: 15
        cornerRadius: 13
        sidePadding: 11
        locked: true
    }
}

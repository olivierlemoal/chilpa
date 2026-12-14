// hot-path: two per collection track row, recycled while it scrolls.
import QtQuick

// The painted part of a row's name, as a link to its page. Without a reference
// it takes nothing, so the row's own clicks go through.
MouseArea {
    id: link
    required property string reference
    signal followed()
    width: Math.min(parent.contentWidth, parent.width)
    height: parent.height
    enabled: reference !== ""
    hoverEnabled: enabled
    cursorShape: Qt.PointingHandCursor
    onClicked: link.followed()
}

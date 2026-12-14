import QtQuick
import app.chilpa.kit
import "qrc:/qt/qml/app/chilpa/kit/qml/Theme"
import "qrc:/qt/qml/app/chilpa/kit/qml/Primitives"

// The names over a collection's columns, drawn as Tracks draws its sheet
// header (TrackSheetHeader): each name on its column, and a column that can
// be filtered carries a chevron and answers a click. A column the collection
// can be ordered by orders it from its name, and filters from its chevron.
// The list that draws the rows says where each column is.
Item {
    id: head

    // [{field, label, x, width}]; `filter` names the field of the rows the
    // column filters, where it can be filtered; `center: true` where the rows
    // centre its values; `sort` names the order the column's name asks for.
    required property var cells
    // Filtered field to selection, as TrackSheetHeader reads it.
    property var filters: ({})
    // The order in use.
    property string order: ""
    signal requested(string field, string label, Item anchor)
    signal sortRequested(string order)

    height: Metrics.rowHeader + Metrics.gap12

    Repeater {
        model: head.cells
        Item {
            id: cell
            required property var modelData
            readonly property string key: typeof modelData.filter === "string" ? modelData.filter : ""
            readonly property bool filter: key !== ""
            readonly property var selection: head.filters[key]
            readonly property bool filtered: selection !== undefined && selection !== null && (typeof selection === "boolean" || selection.length > 0)
            readonly property string sortKey: typeof modelData.sort === "string" ? modelData.sort : ""
            readonly property bool sorted: sortKey !== "" && sortKey === head.order
            // A column that both sorts and filters filters from its chevron only.
            function tap(x) {
                if (filter && (sortKey === "" || x >= arrow.x - Metrics.gap8)) head.requested(key, modelData.label, cell)
                else if (sortKey !== "") head.sortRequested(sortKey)
            }
            objectName: "collectionColumn-" + modelData.field
            // Edges on whole pixels, so the name and the icon stay sharp where the columns split a fraction.
            readonly property real leftEdge: Math.round(modelData.x)
            readonly property real rightEdge: Math.round(modelData.x + modelData.width)
            x: leftEdge - (filter ? Metrics.gap8 : 0)
            // A centred name keeps the whole column, so it sits over the centred values.
            width: Math.max(0, rightEdge - leftEdge - (modelData.center ? 0 : Metrics.gap2))
            height: head.height
            visible: modelData.width > 0
            activeFocusOnTab: filter || sortKey !== ""
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label
            Accessible.onPressAction: if (cell.filter) head.requested(cell.key, modelData.label, cell)
            Keys.onReturnPressed: if (cell.filter) head.requested(cell.key, modelData.label, cell)
            Keys.onEnterPressed: if (cell.filter) head.requested(cell.key, modelData.label, cell)
            Keys.onSpacePressed: cell.tap(0)
            Rectangle {
                anchors.fill: parent
                color: (cell.filtered || hover.hovered || cell.activeFocus) && (cell.filter || cell.sortKey !== "") ? Theme.color.stateHover : "transparent"
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: Metrics.focusRing
                visible: cell.filtered || cell.activeFocus
                color: Theme.color.accent
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: cell.filter ? Metrics.gap8 : 0
                anchors.right: arrow.left
                anchors.rightMargin: cell.filter ? Metrics.gap4 : 0
                anchors.verticalCenter: parent.verticalCenter
                text: cell.modelData.label
                textFormat: Text.PlainText
                horizontalAlignment: cell.modelData.center ? Text.AlignHCenter : Text.AlignLeft
                elide: Text.ElideRight
                font.pointSize: Type.label
                font.weight: cell.filtered || cell.sorted ? Type.bold : Type.medium
                color: cell.filtered ? Theme.color.accent : cell.sorted ? Theme.color.textPrimary : Theme.color.textSecondary
            }
            Icon {
                id: arrow
                anchors.right: parent.right
                anchors.rightMargin: cell.filter ? Metrics.gap8 : 0
                anchors.verticalCenter: parent.verticalCenter
                width: cell.filter ? Metrics.iconSm : 0
                visible: cell.filter
                glyph: cell.filtered ? Icons.filter : Icons.chevronDown
                size: Metrics.iconSm
                color: cell.filtered ? Theme.color.accent : Theme.color.textTertiary
            }
            HoverHandler { id: hover; cursorShape: cell.filter || cell.sortKey !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor }
            TapHandler { enabled: cell.filter || cell.sortKey !== ""; onTapped: point => cell.tap(point.position.x) }
        }
    }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: Metrics.hairline; color: Theme.color.strokeHairline }
}

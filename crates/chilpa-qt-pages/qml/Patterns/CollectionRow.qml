// hot-path: one per entry of a collection shown as a list, recycled while it scrolls.
import QtQuick
import app.chilpa
import app.chilpa.kit
import "qrc:/qt/qml/app/chilpa/kit/qml/Theme"
import "qrc:/qt/qml/app/chilpa/kit/qml/Primitives"

// A collection entry as a text row, without its cover: favorite, title,
// artist, album (or year) and length (or track count).
Item {
    id: row
    required property var entry
    property int tint: 0
    property bool favorites: false
    property bool favoriteBusy: false
    property bool expanded: false
    readonly property bool available: entry.available !== false
    readonly property string detail: entry.album || (entry.year ? String(entry.year) : "")
    readonly property string length: entry.duration_ms > 0 ? clock(entry.duration_ms)
        : entry.tracks > 0 ? I18n.trCount("{} track", "{} tracks", entry.tracks, I18n.rev) : ""
    signal opened()
    signal menuRequested(real x, real y)
    signal favoriteRequested(bool on)
    function clock(ms) {
        const s = Math.round(ms / 1000), two = (n) => (n < 10 ? "0" : "") + n
        return s >= 3600 ? Math.floor(s / 3600) + ":" + two(Math.floor(s / 60) % 60) + ":" + two(s % 60)
            : Math.floor(s / 60) + ":" + two(s % 60)
    }
    implicitHeight: Metrics.rowCompact
    opacity: available ? 1 : Metrics.disabledOpacity

    ListRowSurface {
        anchors.fill: parent
        radius: Metrics.radiusRow
        rowIndex: row.tint
        hovered: hover.hovered
        emphasized: row.expanded
    }
    Item {
        id: heart
        objectName: "collectionRowFavorite"
        width: Metrics.colFavorite
        height: parent.height
        readonly property bool checked: row.entry.favorite === true
        Icon {
            anchors.centerIn: parent
            visible: row.favorites && (heart.checked || hover.hovered) && !row.favoriteBusy
            glyph: heart.checked ? Icons.heartFilled : Icons.heart
            size: Metrics.iconSm
            color: heart.checked ? Theme.color.accent : Theme.color.textSecondary
        }
        TapHandler {
            enabled: row.favorites && !row.favoriteBusy
            gesturePolicy: TapHandler.ReleaseWithinBounds
            onTapped: row.favoriteRequested(!heart.checked)
        }
    }
    component Cell: Text {
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        textFormat: Text.PlainText
        font.pointSize: Type.row
        color: Theme.color.textSecondary
    }
    Item {
        id: cells
        anchors.left: heart.right
        anchors.right: time.left
        anchors.rightMargin: Metrics.gap12
        height: parent.height
        // Title, artist and album share the width 2:1:1.
        readonly property real unit: (width - Metrics.gap12 * 2) / 4 // derived: two gaps between three columns
        Cell { x: 0; width: cells.unit * 2; text: row.entry.title || ""; color: Theme.color.textPrimary }
        Cell { x: cells.unit * 2 + Metrics.gap12; width: cells.unit; text: row.entry.artist || row.entry.subtitle || row.entry.label || "" }
        Cell { x: cells.unit * 3 + Metrics.gap12 * 2; width: cells.unit; text: row.detail }
    }
    Cell {
        id: time
        anchors.right: parent.right
        anchors.rightMargin: Metrics.gap12
        width: Metrics.colTimeCompact
        horizontalAlignment: Text.AlignRight
        text: row.length
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onTapped: (point, button) => {
            if (button === Qt.RightButton) return row.menuRequested(point.position.x, point.position.y)
            if (point.position.x >= cells.x) row.opened()
        }
    }
}

// hot-path: one per entry of a collection shown as a list, recycled while it scrolls.
import QtQuick
import app.chilpa
import app.chilpa.kit
import "qrc:/qt/qml/app/chilpa/kit/qml/Theme"
import "qrc:/qt/qml/app/chilpa/kit/qml/Primitives"
import "qrc:/qt/qml/app/chilpa/kit/qml/Components"
import "qrc:/qt/qml/app/chilpa/qml/Components"

// A collection entry drawn as the track lists draw a track. The track row
// has no pointer handling of its own: the heart, the menu button and the
// rest of the row are resolved here.
Item {
    id: row
    objectName: "collectionRow"
    required property var entry
    required property TrackColumns cols
    property int at: 0
    property bool favorites: false
    property bool favoriteBusy: false
    readonly property bool available: entry.available !== false
    readonly property bool favorite: entry.favorite === true
    readonly property string album: entry.album || (entry.year ? String(entry.year) : "")
    readonly property string duration: entry.duration_ms > 0 ? clock(entry.duration_ms) : ""
    readonly property string added: entry.added_at > 0 ? Qt.formatDate(new Date(entry.added_at * 1000), Locale.ShortFormat) : ""
    signal opened()
    signal menuRequested(real x, real y)
    signal favoriteRequested(bool on)
    function clock(ms) {
        const s = Math.round(ms / 1000), two = (n) => (n < 10 ? "0" : "") + n
        return s >= 3600 ? Math.floor(s / 3600) + ":" + two(Math.floor(s / 60) % 60) + ":" + two(s % 60)
            : Math.floor(s / 60) + ":" + two(s % 60)
    }
    // 1 the heart, 2 the menu button, 0 the rest of the row.
    function actionAt(x) {
        const end = x - cols.moreX
        return end < 0 || !available ? 0 : end < cols.favorite ? (favorites ? 1 : 0) : 2
    }
    implicitHeight: track.height

    TrackRow {
        id: track
        cols: row.cols
        index: row.at
        rowKind: 0
        number: row.at + 1
        title: row.entry.title || ""
        artist: row.entry.artist || row.entry.subtitle || row.entry.label || ""
        album: row.album
        duration: row.duration
        added: row.added
        plays: 0
        quality: ""
        tier: 0
        playing: false
        selected: false
        headerLabel: ""
        headerMeta: ""
        art: ""
        trackId: 0
        available: row.available
        hovered: hover.hovered
        actionHovered: hover.hovered ? row.actionAt(hover.point.position.x) : 0
    }
    // The plugin owns this favorite, not the library: its own heart.
    Icon {
        x: row.cols.moreX + (row.cols.favorite - width) / 2 // derived: centered in the heart's cell
        anchors.verticalCenter: parent.verticalCenter
        visible: row.favorites && row.available && !row.favoriteBusy && row.cols.favorite > 0
        glyph: row.favorite ? Icons.heartFilled : Icons.heart
        filled: row.favorite
        size: Metrics.iconSm
        color: row.favorite ? Theme.color.favorite : track.actionHovered === 1 ? Theme.color.textPrimary : Theme.color.textTertiary
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onTapped: (point, button) => {
            const action = row.actionAt(point.position.x)
            if (button === Qt.RightButton || action === 2) row.menuRequested(point.position.x, point.position.y)
            else if (action === 1) { if (!row.favoriteBusy) row.favoriteRequested(!row.favorite) }
            else row.opened()
        }
    }
}

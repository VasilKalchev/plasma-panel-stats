import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// A titled block in the details popup: heading, optional subtitle, then rows.
ColumnLayout {
    id: section
    property string title
    property string subtitle
    default property alias rows: body.data

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: false
        Kirigami.Heading {
            text: section.title
            level: 4
        }
        PlasmaComponents.Label {
            text: section.subtitle
            textFormat: Text.PlainText
            visible: section.subtitle.length > 0
            opacity: 0.6
            elide: Text.ElideRight
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
        }
    }

    ColumnLayout {
        id: body
        Layout.fillWidth: true
        spacing: 2
    }
}

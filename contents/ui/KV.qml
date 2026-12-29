import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// A "key ........ value" row in the details popup.
RowLayout {
    property alias k: key.text
    property alias v: val.text

    Layout.fillWidth: true

    PlasmaComponents.Label {
        id: key
        opacity: 0.7
    }
    PlasmaComponents.Label {
        id: val
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideLeft
        font.features: { "tnum": 1 }
    }
}

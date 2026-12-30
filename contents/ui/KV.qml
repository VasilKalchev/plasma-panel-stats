import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// A "key ........ value" row in the details popup.
// Plain text: the key can be the name of a program, and any program can put markup there.
RowLayout {
    property alias k: key.text
    property alias v: val.text

    Layout.fillWidth: true

    PlasmaComponents.Label {
        id: key
        textFormat: Text.PlainText
        opacity: 0.7
    }
    PlasmaComponents.Label {
        id: val
        textFormat: Text.PlainText
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideLeft
        font.features: { "tnum": 1 }
    }
}

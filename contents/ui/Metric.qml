pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

// One group on the panel line: a dimmed icon followed by one or more values.
// Each value is { text, sample, warn }: sample is the widest text it normally
// takes, so the width stays steady and the line does not jitter.
RowLayout {
    id: metric

    property url icon
    property var values: []

    spacing: Kirigami.Units.smallSpacing

    // The icons are plain masks, tinted with the theme text color. Their files have a
    // prefix: Kirigami prefers a theme icon of the same name, and a full-color "cpu"
    // turned into a solid square.
    Kirigami.Icon {
        visible: metric.icon.toString() !== ""
        source: metric.icon
        isMask: true
        color: Kirigami.Theme.textColor
        opacity: 0.6
        Layout.preferredWidth: Kirigami.Units.iconSizes.small
        Layout.preferredHeight: Kirigami.Units.iconSizes.small
        Layout.alignment: Qt.AlignVCenter
    }

    Repeater {
        // A count, not the array: the array is new on every sensor update, and the
        // labels would be destroyed and created again each time.
        model: metric.values.length
        delegate: PlasmaComponents.Label {
            id: valueLabel
            required property int index
            readonly property var modelData: metric.values[index] ?? { text: "", sample: "", warn: false }
            text: modelData.text
            color: modelData.warn ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignRight
            font.features: { "tnum": 1 }
            Layout.alignment: Qt.AlignVCenter
            Layout.minimumWidth: sizer.advanceWidth

            TextMetrics {
                id: sizer
                font: valueLabel.font
                text: valueLabel.modelData.sample
            }
        }
    }
}

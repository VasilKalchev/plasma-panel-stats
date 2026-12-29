import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import "panelItems.js" as PanelItems

KCM.SimpleKCM {
    id: page

    property string cfg_panelOrder
    property string cfg_panelValues
    property bool cfg_showIcons
    property int cfg_tempWarn
    property int cfg_usageWarn

    readonly property var order: PanelItems.order(cfg_panelOrder)
    readonly property var chosen: PanelItems.split(cfg_panelValues)

    function move(from, to) {
        const next = order.slice()
        next.splice(to, 0, next.splice(from, 1)[0])
        cfg_panelOrder = next.join(",")
    }
    function choose(id, on) {
        cfg_panelValues = chosen.filter(other => other !== id).concat(on ? [id] : []).join(",")
    }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        QQC2.Label {
            text: "Shown on the panel, in this order:"
        }

        GridLayout {
            columns: 3
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: Kirigami.Units.smallSpacing

            Repeater {
                // A count: the rows stay when the order changes, and a clicked button keeps the focus.
                model: page.order.length
                delegate: RowLayout {
                    required property int index
                    readonly property string name: PanelItems.groups[page.order[index]].name
                    Layout.row: index
                    Layout.column: 0
                    spacing: 0
                    QQC2.ToolButton {
                        icon.name: "arrow-up"
                        display: QQC2.AbstractButton.IconOnly
                        text: "Move " + parent.name + " up"
                        enabled: index > 0
                        onClicked: page.move(index, index - 1)
                    }
                    QQC2.ToolButton {
                        icon.name: "arrow-down"
                        display: QQC2.AbstractButton.IconOnly
                        text: "Move " + parent.name + " down"
                        enabled: index < page.order.length - 1
                        onClicked: page.move(index, index + 1)
                    }
                }
            }
            Repeater {
                model: page.order.length
                delegate: QQC2.Label {
                    required property int index
                    Layout.row: index
                    Layout.column: 1
                    text: PanelItems.groups[page.order[index]].name
                }
            }
            Repeater {
                model: page.order.length
                delegate: Flow {
                    required property int index
                    Layout.row: index
                    Layout.column: 2
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.largeSpacing
                    Repeater {
                        model: PanelItems.groups[page.order[parent.index]].values
                        delegate: QQC2.CheckBox {
                            required property var modelData
                            text: modelData[1]
                            checked: page.chosen.includes(modelData[0])
                            onToggled: page.choose(modelData[0], checked)
                        }
                    }
                }
            }
        }

        QQC2.CheckBox {
            text: "Show icons"
            checked: page.cfg_showIcons
            onToggled: page.cfg_showIcons = checked
        }

        Kirigami.Separator { Layout.fillWidth: true }

        GridLayout {
            columns: 2
            columnSpacing: Kirigami.Units.largeSpacing
            QQC2.Label { text: "Temperatures turn red from:" }
            QQC2.SpinBox {
                from: 30
                to: 120
                value: page.cfg_tempWarn
                textFromValue: v => v + " °C"
                valueFromText: t => parseInt(t) || 80
                onValueModified: page.cfg_tempWarn = value
            }
            QQC2.Label { text: "Memory and disk use turn red from:" }
            QQC2.SpinBox {
                from: 10
                to: 101
                value: page.cfg_usageWarn
                textFromValue: v => v > 100 ? "never" : v + "%"
                valueFromText: t => t === "never" ? 101 : parseInt(t) || 90
                onValueModified: page.cfg_usageWarn = value
            }
        }
    }
}

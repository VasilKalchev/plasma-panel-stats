import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

KCM.SimpleKCM {
    id: page

    // Plasma fills these in and saves them.
    property string cfg_diskId
    property string cfg_diskTempSensor
    property string cfg_gpuId
    property string cfg_netInterface
    property int cfg_updateInterval

    // [{ id, label }], read from the tree of all sensors
    property var disks: []
    property var temps: []
    property var gpus: []
    property var nets: []

    Sensors.SensorTreeModel {
        id: tree
        // The tree fills up in many small steps: read it once they are over.
        onRowsInserted: settle.restart()
        onModelReset: settle.restart()
    }
    Timer { id: settle; interval: 100; running: true; onTriggered: page.readTree() }

    function readTree() {
        const found = { disks: [], temps: [], gpus: [], nets: [] }
        const seen = {}
        const add = (list, id, label) => {
            if (seen[list + id]) return
            seen[list + id] = true
            found[list].push({ id: id, label: label })
        }
        const walk = (parent, parentName) => {
            for (let row = 0; row < tree.rowCount(parent); ++row) {
                const index = tree.index(row, 0, parent)
                const name = String(tree.data(index, Qt.DisplayRole) ?? "")
                const id = String(tree.data(index, Sensors.SensorTreeModel.SensorId) ?? "")
                // The tree also has "[Group]" entries with a pattern like (?!all).* as their id.
                let m
                if ((m = id.match(/^disk\/([^/()]+)\/usedPercent$/)))
                    add("disks", m[1], m[1] === "all" ? "All disks" : parentName)
                else if (/^lmsensors\/.+\/temp\d+$/.test(id))
                    add("temps", id, parentName + ": " + name)
                else if ((m = id.match(/^gpu\/(gpu\d+)\//)))
                    add("gpus", m[1], parentName)
                else if ((m = id.match(/^network\/([^/()]+)\/download$/)) && m[1] !== "all")
                    add("nets", m[1], parentName + " (" + m[1] + ")")
                walk(index, name)
            }
        }
        walk(undefined, "")
        disks = found.disks
        temps = found.temps
        gpus = found.gpus
        nets = found.nets
    }

    // "Automatic", then what this computer has. A saved id that isn't there now stays in the list.
    component IdBox: QQC2.ComboBox {
        property var entries: []
        property string current
        signal picked(string id)

        textRole: "label"
        valueRole: "id"
        implicitWidth: Kirigami.Units.gridUnit * 18
        model: [{ id: "", label: "Automatic" }].concat(entries,
            current && !entries.some(e => e.id === current) ? [{ id: current, label: current + " (not found)" }] : [])
        currentIndex: Math.max(0, model.findIndex(e => e.id === current))
        onActivated: index => {
            picked(model[index].id)
            // Choosing an entry breaks the binding.
            currentIndex = Qt.binding(() => Math.max(0, model.findIndex(e => e.id === current)))
        }
    }

    Kirigami.FormLayout {
        IdBox {
            Kirigami.FormData.label: "Disk:"
            entries: page.disks
            current: page.cfg_diskId
            onPicked: id => page.cfg_diskId = id
        }
        IdBox {
            Kirigami.FormData.label: "Disk temperature:"
            entries: page.temps
            current: page.cfg_diskTempSensor
            onPicked: id => page.cfg_diskTempSensor = id
        }
        IdBox {
            Kirigami.FormData.label: "GPU:"
            entries: page.gpus
            current: page.cfg_gpuId
            onPicked: id => page.cfg_gpuId = id
        }
        IdBox {
            Kirigami.FormData.label: "IP address of:"
            entries: page.nets
            current: page.cfg_netInterface
            onPicked: id => page.cfg_netInterface = id
        }
        QQC2.Label {
            text: "Automatic shows the disk with your home folder, the GPU with the most video memory and the network interface with the default route."
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.disabledTextColor
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            Layout.maximumWidth: Kirigami.Units.gridUnit * 18
        }
        QQC2.SpinBox {
            Kirigami.FormData.label: "Update every:"
            from: 1
            to: 60
            value: Math.round(page.cfg_updateInterval / 1000)
            textFromValue: v => v + " s"
            valueFromText: t => parseInt(t) || 2
            onValueModified: page.cfg_updateInterval = value * 1000
        }
    }
}

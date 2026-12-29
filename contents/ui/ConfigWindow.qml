import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page

    property alias cfg_showCpu: cpu.checked
    property alias cfg_showGpu: gpu.checked
    property alias cfg_showMemory: memory.checked
    property alias cfg_showNetwork: network.checked
    property alias cfg_showDisk: disk.checked
    property alias cfg_showProcesses: processes.checked
    property alias cfg_historyMinutes: history.value

    Kirigami.FormLayout {
        QQC2.CheckBox { id: cpu; Kirigami.FormData.label: "Show:"; text: "CPU" }
        QQC2.CheckBox { id: gpu; text: "GPU" }
        QQC2.CheckBox { id: memory; text: "Memory" }
        QQC2.CheckBox { id: network; text: "Network" }
        QQC2.CheckBox { id: disk; text: "Disk" }
        QQC2.CheckBox { id: processes; text: "Programs that use the most CPU and memory" }
        QQC2.SpinBox {
            id: history
            Kirigami.FormData.label: "Graphs go back:"
            from: 1
            to: 30
            textFromValue: v => v + " min"
            valueFromText: t => parseInt(t) || 3
        }
    }
}

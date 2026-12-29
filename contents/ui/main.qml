import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.quickcharts as Charts

PlasmoidItem {
    id: root

    readonly property int interval: Plasmoid.configuration.updateInterval
    readonly property string disk: "disk/" + Plasmoid.configuration.diskId

    // Values on the panel line turn red only past these limits.
    readonly property int tempWarn: 80
    readonly property int usageWarn: 90

    preferredRepresentation: compactRepresentation
    toolTipMainText: "System stats"
    toolTipSubText: "Click for details"

    // ---- sensors -------------------------------------------------------
    component S: Sensors.Sensor { updateRateLimit: root.interval }
    // Sensors that only the details window shows: subscribed only while it is open.
    component D: S { enabled: root.expanded }

    S { id: cpuUsage;   sensorId: "cpu/all/usage" }
    D { id: cpuUser;    sensorId: "cpu/all/user" }
    D { id: cpuSystem;  sensorId: "cpu/all/system" }
    D { id: cpuWait;    sensorId: "cpu/all/wait" }
    S { id: cpuTemp;    sensorId: "cpu/all/maximumTemperature" }
    D { id: cpuFreq;    sensorId: "cpu/all/averageFrequency" }
    D { id: cpuFreqMax; sensorId: "cpu/all/maximumFrequency" }
    S { id: coreCount;  sensorId: "cpu/all/coreCount" }
    D { id: load1;      sensorId: "cpu/loadaverages/loadaverage1" }
    D { id: load5;      sensorId: "cpu/loadaverages/loadaverage5" }
    D { id: load15;     sensorId: "cpu/loadaverages/loadaverage15" }

    S { id: gpuUsage;   sensorId: "gpu/all/usage" }
    S { id: gpuTemp;    sensorId: "gpu/gpu0/temperature" }
    D { id: gpuTempHot; sensorId: "gpu/gpu0/temp2" }
    D { id: gpuTempMem; sensorId: "gpu/gpu0/temp3" }
    D { id: gpuPower;   sensorId: "gpu/gpu0/power1" }
    D { id: gpuCore;    sensorId: "gpu/gpu0/coreFrequency" }
    D { id: gpuMemClk;  sensorId: "gpu/gpu0/memoryFrequency" }
    D { id: gpuFan;     sensorId: "gpu/gpu0/fan1" }
    D { id: vramUsed;   sensorId: "gpu/gpu0/usedVram" }
    D { id: vramTotal;  sensorId: "gpu/gpu0/totalVram" }
    D { id: vramPct;    sensorId: "gpu/gpu0/usedPercent" }

    S { id: ramPct;     sensorId: "memory/physical/usedPercent" }
    D { id: ramUsed;    sensorId: "memory/physical/used" }
    D { id: ramTotal;   sensorId: "memory/physical/total" }
    D { id: ramApps;    sensorId: "memory/physical/application" }
    D { id: ramCache;   sensorId: "memory/physical/cache" }
    D { id: ramBuffer;  sensorId: "memory/physical/buffer" }
    D { id: swapUsed;   sensorId: "memory/swap/used" }
    D { id: swapTotal;  sensorId: "memory/swap/total" }

    S { id: diskPct;    sensorId: root.disk + "/usedPercent" }
    D { id: diskUsed;   sensorId: root.disk + "/used" }
    D { id: diskTotal;  sensorId: root.disk + "/total" }
    D { id: diskFree;   sensorId: root.disk + "/free" }
    D { id: diskRead;   sensorId: root.disk + "/read" }
    D { id: diskWrite;  sensorId: root.disk + "/write" }
    S { id: diskTemp;   sensorId: Plasmoid.configuration.diskTempSensor }

    S { id: netDown;    sensorId: "network/all/download" }
    S { id: netUp;      sensorId: "network/all/upload" }
    D { id: netTotDown; sensorId: "network/all/totalDownload" }
    D { id: netTotUp;   sensorId: "network/all/totalUpload" }
    D { id: netIp;      sensorId: "network/" + Plasmoid.configuration.netInterface + "/ipv4address" }

    D { id: hostName;   sensorId: "os/system/hostname" }
    D { id: osName;     sensorId: "os/system/prettyName" }
    D { id: upTime;     sensorId: "os/system/uptime" }

    // ---- history (kept at root so it builds up before the popup opens) --
    component H: Charts.HistoryProxySource {
        maximumHistory: 90          // 3 minutes at 2 s
        interval: root.interval
        fillMode: Charts.HistoryProxySource.FillFromStart
    }
    H { id: hCpu;  source: Charts.SingleValueSource { value: cpuUsage.value ?? 0 } }
    H { id: hGpu;  source: Charts.SingleValueSource { value: gpuUsage.value ?? 0 } }
    H { id: hRam;  source: Charts.SingleValueSource { value: ramPct.value ?? 0 } }
    H { id: hDown; source: Charts.SingleValueSource { value: netDown.value ?? 0 } }
    H { id: hUp;   source: Charts.SingleValueSource { value: netUp.value ?? 0 } }

    // Highest CPU temperature of the last 3 minutes, kept like the chart history.
    property var tempHistory: []
    readonly property var tempPeak: ok(cpuTemp) ? Math.max(cpuTemp.value, ...tempHistory) : null
    Timer {
        interval: root.interval
        repeat: true
        running: true
        onTriggered: if (ok(cpuTemp)) root.tempHistory = root.tempHistory.concat(cpuTemp.value).slice(-90)
    }

    // ---- formatting ----------------------------------------------------
    function ok(s) { return s.value !== undefined && s.value !== null && s.value !== "" && !(typeof s.value === "number" && isNaN(s.value)) }
    function pct(s) { return ok(s) ? Math.round(s.value) + "%" : "-" }
    function temp(s) { return ok(s) ? Math.round(s.value) + "°" : "-" }
    function num(s, d) { return ok(s) ? Number(s.value).toFixed(d) : "-" }
    function rate(s) {
        if (!ok(s)) return "-"
        const k = s.value / 1024
        if (k < 1000) return (k < 10 ? k.toFixed(1) : Math.round(k)) + "K"
        const m = k / 1024
        return (m < 10 ? m.toFixed(1) : Math.round(m)) + "M"
    }
    function full(s) { return ok(s) ? s.formattedValue : "-" }
    function str(s) { return ok(s) ? String(s.value) : "-" }
    function over(s, limit) { return ok(s) && s.value >= limit }
    function duration(sec) {
        if (!sec) return "-"
        const d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60)
        return (d ? d + "d " : "") + (d || h ? h + "h " : "") + m + "m"
    }
    function mib(v) { return v >= 1024 ? (v / 1024).toFixed(1) + " GiB" : Math.round(v) + " MiB" }

    // A list that takes the spare height of the window and shows as many rows as fit.
    // Its own size stays at 6 rows, so the window can always be made small again.
    component ProcList: Item {
        id: list
        property var entries: []
        readonly property real step: probe.implicitHeight + 2
        readonly property int fitting: Math.max(6, Math.floor((height + 2) / step))

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 6 * step - 2
        Layout.preferredHeight: 6 * step - 2

        PlasmaComponents.Label { id: probe; text: "X"; visible: false }
        Column {
            width: list.width
            spacing: 2
            Repeater {
                // A count, not the array: the rows stay and only their text changes.
                model: Math.min(list.entries.length, list.fitting)
                delegate: KV {
                    required property int index
                    width: list.width
                    k: list.entries[index]?.name ?? ""
                    v: list.entries[index]?.value ?? ""
                }
            }
        }
    }

    // ---- panel line ----------------------------------------------------
    compactRepresentation: MouseArea {
        Layout.minimumWidth: line.implicitWidth
        Layout.preferredWidth: line.implicitWidth
        onClicked: root.expanded = !root.expanded

        RowLayout {
            id: line
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kirigami.Units.gridUnit

            Metric {
                icon: Qt.resolvedUrl("../icons/cpu.svg")
                values: [
                    { text: pct(cpuUsage), sample: "99%", warn: false },
                    { text: temp(cpuTemp), sample: "99°", warn: over(cpuTemp, tempWarn) }
                ]
            }
            Metric {
                icon: Qt.resolvedUrl("../icons/gpu.svg")
                values: [
                    { text: pct(gpuUsage), sample: "99%", warn: false },
                    { text: temp(gpuTemp), sample: "99°", warn: over(gpuTemp, tempWarn) }
                ]
            }
            Metric {
                icon: Qt.resolvedUrl("../icons/ram.svg")
                values: [
                    { text: pct(ramPct), sample: "99%", warn: over(ramPct, usageWarn) }
                ]
            }
            Metric {
                icon: Qt.resolvedUrl("../icons/ssd.svg")
                values: [
                    { text: pct(diskPct), sample: "99%", warn: over(diskPct, usageWarn) },
                    { text: temp(diskTemp), sample: "99°", warn: over(diskTemp, tempWarn) }
                ]
            }
            Metric {
                icon: Qt.resolvedUrl("../icons/net.svg")
                values: [
                    { text: "↓" + rate(netDown), sample: "↓999K", warn: false },
                    { text: "↑" + rate(netUp), sample: "↑999K", warn: false }
                ]
            }
        }
    }

    // ---- popup ---------------------------------------------------------
    property var topProcs: []   // [{ name, value }], by CPU use
    property var topMem: []     // [{ name, value }], by memory including swap
    property string cpuModel: ""
    property string gpuModel: ""

    // The sensors only report "All" / "GPU 1" as names, so read the models once.
    readonly property string namesCmd: "grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//'; "
        + "glxinfo -B 2>/dev/null | sed -n '/^ *Device:/{s/^ *Device: //; s/ (.*//; p}' | head -n1"
    Component.onCompleted: exec.connectSource(namesCmd)

    P5Support.DataSource {
        id: exec
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === root.namesCmd) {
                const lines = (data.stdout || "").split("\n")
                root.cpuModel = lines[0] || ""
                root.gpuModel = lines[1] || ""
            } else if (source === root.topCmd && data["exit code"] === 0) {
                const cores = Number(coreCount.value) || 1
                root.topProcs = root.rows(data.stdout, f => (Number(f[0]) / cores).toFixed(1) + "%")
            } else if (source === root.memCmd && data["exit code"] === 0) {
                root.topMem = root.rows(data.stdout, f => root.mib(Number(f[0])))
            }
        }
    }

    // Turns "number<TAB>name" lines into list rows.
    function rows(out, format) {
        return out.trim().split("\n").filter(l => l).map(l => {
            const f = l.split("\t")
            return { name: f[1], value: format(f) }
        })
    }

    // Second sample of top gives current CPU use (the first is since process start).
    readonly property string topCmd: "top -b -n 2 -d 1 -o %CPU -e m -w 512 | awk '/^ *PID/{n++;next} "
        + "n==2 && NF>=12 && $12!=\"top\" && c<50 {cmd=$12; for(i=13;i<=NF;i++) cmd=cmd\" \"$i; "
        + "printf \"%s\\t%s\\n\", $9, cmd; c++}'"

    // RAM plus swap, added up per program name (same sum as ram-usage/snap.sh).
    // cat, because awk stops at a process that exits while it is reading.
    readonly property string memCmd: "cat /proc/[0-9]*/status 2>/dev/null | awk '/^Name:/{n=substr($0,7)} "
        + "/^RssAnon:/{m[n]+=$2} /^VmSwap:/{m[n]+=$2} "
        + "END{for(n in m) printf \"%.1f\\t%s\\n\", m[n]/1024, n}' | sort -rn | head -n 50"

    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: root.expanded
        onTriggered: {
            exec.connectSource(root.topCmd)
            exec.connectSource(root.memCmd)
        }
    }

    fullRepresentation: ColumnLayout {
        id: details
        // The window is as wide as the panel: equal minimum and maximum lock the width.
        // The height can be dragged: Plasma keeps the chosen one in popupHeight.
        // length is the visible panel, its window is wider. The popup window adds its frame to this item.
        readonly property int panelWidth: root.compactRepresentationItem?.Window.window?.length ?? 0
        readonly property int framePadding: (Window.window?.leftPadding ?? 0) + (Window.window?.rightPadding ?? 0)
        readonly property int wantedWidth: Math.max(Kirigami.Units.gridUnit * 38, panelWidth - framePadding)
        Layout.minimumWidth: wantedWidth
        Layout.preferredWidth: wantedWidth
        Layout.maximumWidth: wantedWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: Kirigami.Units.largeSpacing

        // header: host, OS, uptime, load
        RowLayout {
            Layout.fillWidth: true
            Kirigami.Heading { text: str(hostName); level: 3 }
            PlasmaComponents.Label { text: str(osName); opacity: 0.6; Layout.fillWidth: true; elide: Text.ElideRight }
            PlasmaComponents.Label {
                opacity: 0.8
                font.features: { "tnum": 1 }
                text: "up " + duration(upTime.value) + "    load " + num(load1, 2) + "  " + num(load5, 2) + "  " + num(load15, 2)
            }
        }

        Kirigami.Separator { Layout.fillWidth: true }

        GridLayout {
            columns: 2
            columnSpacing: Kirigami.Units.gridUnit * 2
            rowSpacing: Kirigami.Units.largeSpacing * 2
            Layout.fillWidth: true
            Layout.fillHeight: false

            Section {
                title: "CPU"
                subtitle: root.cpuModel
                Spark { valueSources: [hCpu] }
                // per-core usage
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Kirigami.Units.gridUnit - 2
                    Layout.maximumHeight: Kirigami.Units.gridUnit - 2
                    spacing: Kirigami.Units.smallSpacing
                    Repeater {
                        model: Number(coreCount.value) || 0
                        delegate: Item {
                            required property int index
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            D { id: core; sensorId: "cpu/cpu" + index + "/usage" }
                            Rectangle {
                                anchors.fill: parent
                                color: Kirigami.Theme.textColor
                                opacity: 0.07
                                radius: 1
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: parent.height * Math.min(1, (core.value || 0) / 100)
                                color: Kirigami.Theme.highlightColor
                                opacity: 0.5
                                radius: 1
                            }
                        }
                    }
                }
                KV { k: "Usage"; v: full(cpuUsage) + "   (user " + pct(cpuUser) + ", system " + pct(cpuSystem) + ", wait " + pct(cpuWait) + ")" }
                KV { k: "Temperature"; v: full(cpuTemp) + "   (highest in 3 min " + temp({ value: root.tempPeak }) + ")" }
                KV { k: "Frequency"; v: full(cpuFreq) + "   (max " + full(cpuFreqMax) + ")" }
            }

            Section {
                title: "GPU"
                subtitle: root.gpuModel
                Spark { valueSources: [hGpu] }
                KV { k: "Usage"; v: full(gpuUsage) }
                KV { k: "Temperature"; v: full(gpuTemp) + "   (hotspot " + full(gpuTempHot) + ", memory " + full(gpuTempMem) + ")" }
                KV { k: "Power"; v: full(gpuPower) }
                KV { k: "Clocks"; v: full(gpuCore) + " core, " + full(gpuMemClk) + " memory" }
                KV { k: "Fan"; v: full(gpuFan) }
                KV { k: "VRAM"; v: full(vramUsed) + " / " + full(vramTotal) + "   (" + pct(vramPct) + ")" }
            }

            Section {
                title: "Memory"
                subtitle: full(ramUsed) + " of " + full(ramTotal)
                Spark { valueSources: [hRam] }
                KV { k: "Used"; v: full(ramUsed) + "   (" + pct(ramPct) + ")" }
                KV { k: "Applications"; v: full(ramApps) }
                KV { k: "Cache"; v: full(ramCache) }
                KV { k: "Buffers"; v: full(ramBuffer) }
                KV { k: "Swap"; v: full(swapUsed) + " / " + full(swapTotal) }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing * 2

                Section {
                    title: "Network"
                    subtitle: Plasmoid.configuration.netInterface + "  " + str(netIp)
                    Spark { valueSources: [hDown, hUp]; maximum: 0 }
                    KV { k: "Download"; v: full(netDown) + "   (" + full(netTotDown) + " since boot)" }
                    KV { k: "Upload"; v: full(netUp) + "   (" + full(netTotUp) + " since boot)" }
                }

                Section {
                    title: "SSD"
                    subtitle: full(diskFree) + " free"
                    KV { k: "Used"; v: full(diskUsed) + " / " + full(diskTotal) + "   (" + pct(diskPct) + ")" }
                    KV { k: "Temperature"; v: full(diskTemp) }
                    KV { k: "Read / write"; v: full(diskRead) + " / " + full(diskWrite) }
                }
            }
        }

        Kirigami.Separator { Layout.fillWidth: true }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Kirigami.Units.gridUnit * 2

            Section {
                title: "Most CPU"
                subtitle: "share of all CPU"
                Layout.preferredWidth: 1   // equal halves
                ProcList { entries: root.topProcs }
            }

            Section {
                title: "Most memory"
                subtitle: "per program, with swap"
                Layout.preferredWidth: 1
                ProcList { entries: root.topMem }
            }
        }

        PlasmaComponents.Button {
            Layout.alignment: Qt.AlignRight
            icon.name: "utilities-system-monitor"
            text: "Open System Monitor"
            onClicked: {
                exec.connectSource("plasma-systemmonitor >/dev/null 2>&1 &")
                root.expanded = false
            }
        }
    }
}

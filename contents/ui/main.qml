import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.quickcharts as Charts
import "panelItems.js" as PanelItems

PlasmoidItem {
    id: root

    readonly property int interval: Plasmoid.configuration.updateInterval

    // What the settings leave on automatic comes from detect.sh, the GPU from pickGpu().
    property var detected: ({})
    property string bestGpu: "gpu0"
    readonly property string disk: "disk/" + (Plasmoid.configuration.diskId || detected.disk || "all")
    readonly property string diskTempId: Plasmoid.configuration.diskTempSensor || detected.diskTemp || ""
    readonly property string gpu: "gpu/" + (Plasmoid.configuration.gpuId || bestGpu)
    readonly property string net: Plasmoid.configuration.netInterface || detected.net || ""

    // Values on the panel line turn red only past these limits.
    readonly property int tempWarn: Plasmoid.configuration.tempWarn
    readonly property int usageWarn: Plasmoid.configuration.usageWarn

    readonly property var panelOrder: PanelItems.order(Plasmoid.configuration.panelOrder)
    readonly property var panelValues: PanelItems.split(Plasmoid.configuration.panelValues)
    function shows(id) { return panelValues.includes(id) }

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
    S { id: cpuFreq;    sensorId: "cpu/all/averageFrequency"; enabled: root.expanded || root.shows("cpuFreq") }
    D { id: cpuFreqMax; sensorId: "cpu/all/maximumFrequency" }
    S { id: coreCount;  sensorId: "cpu/all/coreCount" }
    S { id: load1;      sensorId: "cpu/loadaverages/loadaverage1"; enabled: root.expanded || root.shows("load") }
    D { id: load5;      sensorId: "cpu/loadaverages/loadaverage5" }
    D { id: load15;     sensorId: "cpu/loadaverages/loadaverage15" }

    S { id: gpuUsage;   sensorId: root.gpu + "/usage" }
    S { id: gpuTemp;    sensorId: root.gpu + "/temperature" }
    // On AMD cards: the hotspot ("junction") and the memory.
    D { id: gpuTempHot; sensorId: root.gpu + "/temp2" }
    D { id: gpuTempMem; sensorId: root.gpu + "/temp3" }
    S { id: gpuPower;   sensorId: root.gpu + "/power"; enabled: root.expanded || root.shows("gpuPower") }
    S { id: gpuPower1;  sensorId: root.gpu + "/power1"; enabled: root.expanded || root.shows("gpuPower") }   // AMD cards may list "power" and never fill it
    D { id: gpuCore;    sensorId: root.gpu + "/coreFrequency" }
    D { id: gpuMemClk;  sensorId: root.gpu + "/memoryFrequency" }
    D { id: gpuFan;     sensorId: root.gpu + "/fan1" }
    S { id: vramUsed;   sensorId: root.gpu + "/usedVram"; enabled: root.expanded || root.shows("vram") }
    D { id: vramTotal;  sensorId: root.gpu + "/totalVram" }
    D { id: vramPct;    sensorId: root.gpu + "/usedPercent" }

    S { id: ramPct;     sensorId: "memory/physical/usedPercent" }
    S { id: ramUsed;    sensorId: "memory/physical/used"; enabled: root.expanded || root.shows("ramUsed") }
    D { id: ramTotal;   sensorId: "memory/physical/total" }
    D { id: ramApps;    sensorId: "memory/physical/application" }
    D { id: ramCache;   sensorId: "memory/physical/cache" }
    D { id: ramBuffer;  sensorId: "memory/physical/buffer" }
    D { id: swapUsed;   sensorId: "memory/swap/used" }
    D { id: swapTotal;  sensorId: "memory/swap/total" }

    S { id: diskPct;    sensorId: root.disk + "/usedPercent"; enabled: root.expanded || root.shows("diskPct") }
    D { id: diskUsed;   sensorId: root.disk + "/used" }
    D { id: diskTotal;  sensorId: root.disk + "/total" }
    S { id: diskFree;   sensorId: root.disk + "/free"; enabled: root.expanded || root.shows("diskFree") }
    S { id: diskRead;   sensorId: root.disk + "/read"; enabled: root.expanded || root.shows("diskRead") }
    S { id: diskWrite;  sensorId: root.disk + "/write"; enabled: root.expanded || root.shows("diskWrite") }
    S { id: diskTemp;   sensorId: root.diskTempId; enabled: root.expanded || root.shows("diskTemp") }

    S { id: netDown;    sensorId: "network/all/download" }
    S { id: netUp;      sensorId: "network/all/upload" }
    D { id: netTotDown; sensorId: "network/all/totalDownload" }
    D { id: netTotUp;   sensorId: "network/all/totalUpload" }
    D { id: netIp;      sensorId: root.net ? "network/" + root.net + "/ipv4address" : "" }

    D { id: hostName;   sensorId: "os/system/hostname" }
    D { id: osName;     sensorId: "os/system/prettyName" }
    D { id: upTime;     sensorId: "os/system/uptime" }

    // The GPU with the most memory is the fast one, on a laptop with two.
    Instantiator {
        id: gpus
        model: 4
        delegate: S {
            required property int index
            readonly property string gpuId: "gpu" + index
            sensorId: "gpu/" + gpuId + "/totalVram"
            updateRateLimit: 60000
            onValueChanged: root.pickGpu()
        }
    }
    function pickGpu() {
        let best = "gpu0", most = 0
        for (let i = 0; i < gpus.count; ++i) {
            const g = gpus.objectAt(i)
            if (g && Number(g.value) > most) {
                most = Number(g.value)
                best = g.gpuId
            }
        }
        bestGpu = best
    }

    // ---- history (kept at root so it builds up before the popup opens) --
    // At least two values: a line needs two points.
    readonly property int historyLength: Math.max(2, Math.round(Plasmoid.configuration.historyMinutes * 60000 / interval))
    component H: Charts.HistoryProxySource {
        maximumHistory: root.historyLength
        interval: root.interval
        fillMode: Charts.HistoryProxySource.FillFromStart
    }
    H { id: hCpu;  source: Charts.SingleValueSource { value: cpuUsage.value ?? 0 } }
    H { id: hGpu;  source: Charts.SingleValueSource { value: gpuUsage.value ?? 0 } }
    H { id: hRam;  source: Charts.SingleValueSource { value: ramPct.value ?? 0 } }
    H { id: hDown; source: Charts.SingleValueSource { value: netDown.value ?? 0 } }
    H { id: hUp;   source: Charts.SingleValueSource { value: netUp.value ?? 0 } }

    // Highest CPU temperature, kept like the chart history.
    property var tempHistory: []
    readonly property var tempPeak: ok(cpuTemp) ? Math.max(cpuTemp.value, ...tempHistory) : null
    Timer {
        interval: root.interval
        repeat: true
        running: true
        onTriggered: if (ok(cpuTemp)) root.tempHistory = root.tempHistory.concat(cpuTemp.value).slice(-root.historyLength)
    }

    // ---- formatting ----------------------------------------------------
    function ok(s) { return s.value !== undefined && s.value !== null && s.value !== "" && !(typeof s.value === "number" && isNaN(s.value)) }
    // Whether this computer has the sensor at all. Known also while it isn't being read.
    function has(s) { return s.sensorId !== "" && s.name !== "" }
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

    // 7.9G, 76G, 1.7T
    function size(s) {
        if (!ok(s)) return "-"
        const g = s.value / 1073741824
        const v = g < 1000 ? g : g / 1024
        return (v < 10 ? v.toFixed(1) : Math.round(v)) + (g < 1000 ? "G" : "T")
    }

    // One value of the panel line, or null when this computer has no sensor for it.
    function panelValue(id) {
        const plain = (text, sample) => ({ text: text, sample: sample, warn: false })
        const heat = s => has(s) ? { text: temp(s), sample: "99°", warn: over(s, tempWarn) } : null
        const use = s => ({ text: pct(s), sample: "99%", warn: over(s, usageWarn) })
        switch (id) {
        case "cpuUsage": return plain(pct(cpuUsage), "99%")
        case "cpuTemp": return heat(cpuTemp)
        case "cpuFreq": return plain(ok(cpuFreq) ? (cpuFreq.value / 1000).toFixed(1) + "GHz" : "-", "9.9GHz")
        case "load": return plain(num(load1, 2), "9.99")
        case "gpuUsage": return has(gpuUsage) ? plain(pct(gpuUsage), "99%") : null
        case "gpuTemp": return heat(gpuTemp)
        case "vram": return has(vramUsed) ? plain(size(vramUsed), "9.9G") : null
        case "gpuPower": return has(gpuPower) || has(gpuPower1) ? plain(num(ok(gpuPower) ? gpuPower : gpuPower1, 0) + "W", "199W") : null
        case "ramPct": return use(ramPct)
        case "ramUsed": return plain(size(ramUsed), "9.9G")
        case "diskPct": return use(diskPct)
        case "diskTemp": return heat(diskTemp)
        case "diskFree": return plain(size(diskFree) + " free", "999G free")
        case "diskRead": return plain("R " + rate(diskRead), "R 999K")
        case "diskWrite": return plain("W " + rate(diskWrite), "W 999K")
        case "netDown": return plain("↓" + rate(netDown), "↓999K")
        case "netUp": return plain("↑" + rate(netUp), "↑999K")
        }
        return null
    }

    // ---- panel line ----------------------------------------------------
    compactRepresentation: MouseArea {
        Layout.minimumWidth: line.implicitWidth
        Layout.preferredWidth: line.implicitWidth
        // A press outside the open window closes it, before the click arrives here.
        property bool wasExpanded: false
        onPressed: wasExpanded = root.expanded
        onClicked: root.expanded = !wasExpanded

        RowLayout {
            id: line
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kirigami.Units.gridUnit

            Repeater {
                model: root.panelOrder
                delegate: Metric {
                    required property string modelData
                    visible: values.length > 0
                    icon: Plasmoid.configuration.showIcons ? Qt.resolvedUrl("../icons/compactstats-" + modelData + ".svg") : ""
                    values: PanelItems.groups[modelData].values.filter(v => root.shows(v[0])).map(v => root.panelValue(v[0])).filter(v => v)
                }
            }
            // Something to click when nothing is chosen, or nothing chosen exists here.
            Kirigami.Icon {
                visible: !root.panelValues.some(id => root.panelValue(id))
                source: "utilities-system-monitor"
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
        }
    }

    // ---- popup ---------------------------------------------------------
    property var topProcs: []   // [{ name, value }], by CPU use
    property var topMem: []     // [{ name, value }], by memory including swap
    property string cpuModel: ""
    property string glGpuModel: ""

    // glxinfo has the nicer GPU name, but on a computer with two it may mean the other one.
    // The sensor's looks like "Navi 23 [Radeon RX 6650 XT / 6700S / 6800S]".
    S { id: gpuName; sensorId: root.gpu + "/name"; updateRateLimit: 60000 }
    readonly property bool severalGpus: gpus.count > 1 && has(gpus.objectAt(1))
    readonly property string gpuModel: {
        if (glGpuModel && !severalGpus) return glGpuModel
        const name = ok(gpuName) ? String(gpuName.value) : ""
        return name.match(/\[(.+)\]/)?.[1] ?? name
    }
    // echo, so that the CPU keeps its line where it has no "model name", as on ARM.
    readonly property string namesCmd: "echo \"$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//')\"; "
        + "glxinfo -B 2>/dev/null | sed -n '/^ *Device:/{s/^ *Device: //; s/ (.*//; p}' | head -n1"
    readonly property string detectCmd: "sh '" + decodeURIComponent(String(Qt.resolvedUrl("../code/detect.sh")).replace("file://", "")).replace(/'/g, "'\\''") + "'"
    Component.onCompleted: {
        exec.connectSource(namesCmd)
        exec.connectSource(detectCmd)
    }
    // Again when the window opens: a laptop may have moved from cable to Wi-Fi.
    onExpandedChanged: if (root.expanded) exec.connectSource(detectCmd)

    P5Support.DataSource {
        id: exec
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === root.namesCmd) {
                const lines = (data.stdout || "").split("\n")
                root.cpuModel = lines[0] || ""
                root.glGpuModel = lines[1] || ""
            } else if (source === root.detectCmd) {
                const found = {}
                for (const line of (data.stdout || "").split("\n")) {
                    const at = line.indexOf("=")
                    if (at > 0) found[line.slice(0, at)] = line.slice(at + 1)
                }
                root.detected = found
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
    // No home folder: a toprc saved there can change the columns and the units.
    readonly property string topCmd: "HOME=/nonexistent XDG_CONFIG_HOME=/nonexistent LC_ALL=C.UTF-8 top -b -n 2 -d 1 -o %CPU -e m -w 512 | awk '/^ *PID/{n++;next} "
        + "n==2 && NF>=12 && $12!=\"top\" && c<50 {cmd=$12; for(i=13;i<=NF;i++) cmd=cmd\" \"$i; "
        + "printf \"%s\\t%s\\n\", $9, cmd; c++}'"

    // RAM plus swap, added up per program name (private memory only).
    // cat, because awk stops at a process that exits while it is reading.
    readonly property string memCmd: "export LC_ALL=C.UTF-8; cat /proc/[0-9]*/status 2>/dev/null | awk '/^Name:/{n=substr($0,7)} "
        + "/^RssAnon:/{m[n]+=$2} /^VmSwap:/{m[n]+=$2} "
        + "END{for(n in m) printf \"%.1f\\t%s\\n\", m[n]/1024, n}' | sort -rn | head -n 50"

    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: root.expanded && Plasmoid.configuration.showProcesses
        onTriggered: {
            exec.connectSource(root.topCmd)
            exec.connectSource(root.memCmd)
        }
    }

    fullRepresentation: ColumnLayout {
        // The window is as wide as a short panel: equal minimum and maximum lock the width.
        // A panel across the whole screen would stretch it too far, so there it has its normal width.
        // The height can be dragged: Plasma keeps the chosen one in popupHeight.
        // length is the visible panel, its window is wider. The popup window adds its frame to this item.
        readonly property int panelWidth: root.compactRepresentationItem?.Window.window?.length ?? 0
        readonly property int framePadding: (Window.window?.leftPadding ?? 0) + (Window.window?.rightPadding ?? 0)
        readonly property int normalWidth: Kirigami.Units.gridUnit * 38
        readonly property int wantedWidth: {
            const asPanel = panelWidth - framePadding
            return asPanel > normalWidth && asPanel <= normalWidth * 1.5 ? asPanel : normalWidth
        }
        Layout.minimumWidth: wantedWidth
        Layout.preferredWidth: wantedWidth
        Layout.maximumWidth: wantedWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight
        spacing: Kirigami.Units.largeSpacing

        // Rows appear once their sensors are known, just after the first opening. Plasma then
        // raises the minimum height, but does not always make the open window taller.
        Timer {
            readonly property var win: parent.Window.window
            interval: 200
            repeat: true
            running: root.expanded && win !== null && win.height < win.minimumHeight
            onTriggered: win.height = win.minimumHeight
        }

        // header: host, OS, uptime, load
        RowLayout {
            Layout.fillWidth: true
            Kirigami.Heading { text: str(hostName); textFormat: Text.PlainText; level: 3 }
            PlasmaComponents.Label { text: str(osName); textFormat: Text.PlainText; opacity: 0.6; Layout.fillWidth: true; elide: Text.ElideRight }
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
                visible: Plasmoid.configuration.showCpu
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
                KV { visible: has(cpuTemp); k: "Temperature"; v: full(cpuTemp) + "   (highest in " + Plasmoid.configuration.historyMinutes + " min " + temp({ value: root.tempPeak }) + ")" }
                KV { k: "Frequency"; v: full(cpuFreq) + "   (max " + full(cpuFreqMax) + ")" }
            }

            Section {
                visible: Plasmoid.configuration.showGpu && (has(gpuUsage) || has(gpuTemp))
                title: "GPU"
                subtitle: root.gpuModel
                Spark { valueSources: [hGpu] }
                KV { k: "Usage"; v: full(gpuUsage) }
                KV {
                    visible: has(gpuTemp)
                    k: "Temperature"
                    v: full(gpuTemp) + (/junction/i.test(gpuTempHot.name) ? "   (hotspot " + full(gpuTempHot) + ", memory " + full(gpuTempMem) + ")" : "")
                }
                KV { visible: has(gpuPower) || has(gpuPower1); k: "Power"; v: full(ok(gpuPower) ? gpuPower : gpuPower1) }
                KV { visible: has(gpuCore); k: "Clocks"; v: full(gpuCore) + " core" + (has(gpuMemClk) ? ", " + full(gpuMemClk) + " memory" : "") }
                KV { visible: has(gpuFan); k: "Fan"; v: full(gpuFan) }
                KV { visible: has(vramTotal); k: "VRAM"; v: full(vramUsed) + " / " + full(vramTotal) + "   (" + pct(vramPct) + ")" }
            }

            Section {
                visible: Plasmoid.configuration.showMemory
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
                visible: Plasmoid.configuration.showNetwork || Plasmoid.configuration.showDisk
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing * 2

                Section {
                    visible: Plasmoid.configuration.showNetwork
                    title: "Network"
                    subtitle: root.net ? root.net + "  " + str(netIp) : ""
                    Spark { valueSources: [hDown, hUp]; maximum: 0 }
                    KV { k: "Download"; v: full(netDown) + "   (" + full(netTotDown) + " since boot)" }
                    KV { k: "Upload"; v: full(netUp) + "   (" + full(netTotUp) + " since boot)" }
                }

                Section {
                    visible: Plasmoid.configuration.showDisk
                    title: "Disk"
                    subtitle: full(diskFree) + " free"
                    KV { k: "Used"; v: full(diskUsed) + " / " + full(diskTotal) + "   (" + pct(diskPct) + ")" }
                    KV { visible: has(diskTemp); k: "Temperature"; v: full(diskTemp) }
                    KV { k: "Read / write"; v: full(diskRead) + " / " + full(diskWrite) }
                }
            }
        }

        // Takes the spare height when the lists don't.
        Item { visible: !Plasmoid.configuration.showProcesses; Layout.fillHeight: true }

        Kirigami.Separator { visible: Plasmoid.configuration.showProcesses; Layout.fillWidth: true }

        RowLayout {
            visible: Plasmoid.configuration.showProcesses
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
                // kstart gives it a systemd scope of its own. A plain child of plasmashell
                // is killed with it when the panels restart.
                exec.connectSource("(kstart --application org.kde.plasma-systemmonitor || plasma-systemmonitor) >/dev/null 2>&1 &")
                root.expanded = false
            }
        }
    }
}

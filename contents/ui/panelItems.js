.pragma library

// What the panel line can show. The settings store the ids: main.qml's
// panelValue() has a case for each value.
const groups = {
    cpu: { name: "CPU", values: [["cpuUsage", "Use"], ["cpuTemp", "Temperature"], ["cpuFreq", "Frequency"], ["load", "Load average"]] },
    gpu: { name: "GPU", values: [["gpuUsage", "Use"], ["gpuTemp", "Temperature"], ["vram", "Video memory"], ["gpuPower", "Power"]] },
    ram: { name: "Memory", values: [["ramPct", "Use"], ["ramUsed", "Used size"]] },
    disk: { name: "Disk", values: [["diskPct", "Use"], ["diskTemp", "Temperature"], ["diskFree", "Free size"], ["diskRead", "Read"], ["diskWrite", "Write"]] },
    net: { name: "Network", values: [["netDown", "Download"], ["netUp", "Upload"]] }
}

function split(text) {
    return (text || "").split(",").filter(id => id)
}

// The saved order without unknown groups, then the groups it doesn't mention.
function order(text) {
    const known = Object.keys(groups)
    const saved = split(text).filter((id, i, all) => known.includes(id) && all.indexOf(id) === i)
    return saved.concat(known.filter(id => !saved.includes(id)))
}

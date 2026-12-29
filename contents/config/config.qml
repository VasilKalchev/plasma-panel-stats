import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: "Panel"
        icon: "configure"
        source: "ConfigPanel.qml"
    }
    ConfigCategory {
        name: "Window"
        icon: "window"
        source: "ConfigWindow.qml"
    }
    ConfigCategory {
        name: "Hardware"
        icon: "utilities-system-monitor"
        source: "ConfigHardware.qml"
    }
}

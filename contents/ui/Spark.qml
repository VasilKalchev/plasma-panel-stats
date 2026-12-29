import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.quickcharts as Charts

// Small history chart. The first source uses the theme highlight color, the
// second (if any) the text color, so no extra colors are introduced.
Charts.LineChart {
    property real maximum: 100   // 0 = scale automatically

    Layout.fillWidth: true
    Layout.preferredHeight: Kirigami.Units.gridUnit * 2

    direction: Charts.XYChart.ZeroAtEnd   // newest on the right, moving left
    smooth: true
    lineWidth: 1
    fillOpacity: 0.15
    yRange.from: 0
    yRange.to: maximum
    yRange.automatic: maximum <= 0
    colorSource: Charts.ArraySource {
        array: [Kirigami.Theme.highlightColor, Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.6)]
    }
}

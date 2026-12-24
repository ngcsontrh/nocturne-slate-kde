import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Metrics row: Humidity / Wind / Pressure
RowLayout {
    id: row

    required property var controller
    required property var theme

    spacing: 8

    Repeater {
        model: row.controller.metrics
        Rectangle {
            required property var modelData
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            radius: 9
            color: row.theme.cardBg
            border.width: 1
            border.color: row.theme.hairline

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 1
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: modelData.label
                    font.pixelSize: 10
                    color: row.theme.textMuted
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: modelData.value
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: row.theme.textPrimary
                }
            }
        }
    }
}

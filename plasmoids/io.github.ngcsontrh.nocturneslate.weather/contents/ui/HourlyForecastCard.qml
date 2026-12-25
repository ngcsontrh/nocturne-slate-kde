import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Hourly forecast strip (next 6 hours)
Rectangle {
    id: card

    required property var controller
    required property var theme

    radius: 10
    color: theme.cardBg
    border.width: 1
    border.color: theme.hairline

    RowLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 2

        Repeater {
            model: card.controller.hourlyList
            ColumnLayout {
                required property var modelData
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 2

                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: modelData.time
                    font.pixelSize: 10
                    color: card.theme.textMuted
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: card.controller.weatherMeta(modelData.code, true).icon
                    font.pixelSize: 15
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: card.controller.formatTemp(modelData.temp)
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: card.theme.textPrimary
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: 12
                    text: modelData.rain > 0 ? modelData.rain + "%" : ""
                    font.pixelSize: 9
                    color: card.theme.accentSky
                }
            }
        }
    }
}

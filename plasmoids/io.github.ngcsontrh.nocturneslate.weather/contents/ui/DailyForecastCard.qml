import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// 5-day forecast card with cyan temperature range bars
Rectangle {
    id: card

    required property var controller
    required property var theme

    radius: 10
    color: theme.cardBg
    border.width: 1
    border.color: theme.hairline

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        spacing: 2

        Repeater {
            model: card.controller.dailyList
            RowLayout {
                required property var modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8

                PlasmaComponents.Label {
                    Layout.preferredWidth: 42
                    text: modelData.label
                    font.pixelSize: 11
                    font.weight: modelData.label === "Today" ? Font.DemiBold : Font.Normal
                    color: card.theme.textPrimary
                }
                PlasmaComponents.Label {
                    Layout.preferredWidth: 20
                    horizontalAlignment: Text.AlignHCenter
                    text: card.controller.weatherMeta(modelData.code, true).icon
                    font.pixelSize: 13
                }
                PlasmaComponents.Label {
                    Layout.preferredWidth: 28
                    horizontalAlignment: Text.AlignRight
                    text: modelData.rain > 0 ? modelData.rain + "%" : ""
                    font.pixelSize: 10
                    color: card.theme.accentSky
                }
                PlasmaComponents.Label {
                    Layout.preferredWidth: 28
                    horizontalAlignment: Text.AlignRight
                    text: card.controller.formatTemp(modelData.min)
                    font.pixelSize: 11
                    color: card.theme.textMuted
                }
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 5

                    Rectangle {
                        anchors.fill: parent
                        radius: 3
                        color: card.theme.barTrackBg
                    }
                    Rectangle {
                        x: parent.width * modelData.barStart
                        width: Math.max(8, parent.width * modelData.barWidth)
                        height: parent.height
                        radius: 3
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: card.theme.accentSky }
                            GradientStop { position: 1.0; color: card.theme.accentCyan }
                        }
                    }
                }
                PlasmaComponents.Label {
                    Layout.preferredWidth: 28
                    text: card.controller.formatTemp(modelData.max)
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: card.theme.textPrimary
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Hero current weather card
Rectangle {
    id: card

    required property var controller
    required property var theme

    radius: 12
    color: theme.cardBg
    border.width: 1
    border.color: theme.cardBorder

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                PlasmaComponents.Label {
                    text: card.controller.cityName
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: card.theme.textPrimary
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                PlasmaComponents.Label {
                    text: card.controller.subtitleText
                    font.pixelSize: 10
                    color: card.controller.errorText.length > 0 ? card.theme.errorColor : card.theme.textMuted
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
            PlasmaComponents.Label {
                text: card.controller.currentMeta.icon
                font.pixelSize: 32
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            PlasmaComponents.Label {
                text: card.controller.formatTemp(card.controller.currentTemp)
                font.pixelSize: 38
                font.weight: Font.Light
                color: card.theme.textPrimary
            }

            ColumnLayout {
                spacing: 2
                PlasmaComponents.Label {
                    text: card.controller.currentMeta.label
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: card.theme.accentCyan
                }
                PlasmaComponents.Label {
                    text: "Feels like " + card.controller.formatTemp(card.controller.feelsLike)
                    font.pixelSize: 11
                    color: card.theme.textMuted
                }
            }
        }
    }
}

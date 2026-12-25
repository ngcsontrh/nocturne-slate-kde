import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Empty-state prompt shown until the user manually enters and selects a location
Rectangle {
    id: prompt

    required property var theme

    radius: 12
    color: theme.cardBg
    border.width: 1
    border.color: theme.cardBorder

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 52
            Layout.preferredHeight: 52
            radius: 26
            color: prompt.theme.accentHoverBg
            border.width: 1
            border.color: prompt.theme.compactBorder

            PlasmaComponents.Label {
                anchors.centerIn: parent
                text: "📍"
                font.pixelSize: 22
            }
        }

        PlasmaComponents.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: "No location selected"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: prompt.theme.textPrimary
        }

        PlasmaComponents.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: "Type a city name in the search bar above and select a result to display weather."
            font.pixelSize: 11
            lineHeight: 1.35
            color: prompt.theme.textMuted
        }
    }
}

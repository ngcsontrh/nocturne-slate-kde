import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

// Floating autocomplete dropdown overlay (appears below the search bar)
Rectangle {
    id: dropdown

    required property var controller
    required property var theme

    visible: controller.dropdownOpen && (controller.suggestions.length > 0 || controller.searchStatus.length > 0)
    height: Math.min(256, dropCol.implicitHeight + 10)
    clip: true
    radius: 10
    color: theme.dropBg
    border.width: 1
    border.color: theme.dropBorder
    z: 50

    Column {
        id: dropCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 5
        spacing: 2

        PlasmaComponents.Label {
            visible: dropdown.controller.searchStatus.length > 0
            width: parent.width
            topPadding: 8
            bottomPadding: 8
            text: dropdown.controller.searchStatus
            font.pixelSize: 11
            color: dropdown.theme.textMuted
            horizontalAlignment: Text.AlignHCenter
        }

        Repeater {
            model: dropdown.controller.suggestions
            Rectangle {
                required property var modelData
                width: dropCol.width
                height: 42
                radius: 7
                color: itemMouse.containsMouse ? Qt.rgba(0.0, 0.898, 1.0, 0.16) : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 1
                        PlasmaComponents.Label {
                            text: modelData.name
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: dropdown.theme.textPrimary
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        PlasmaComponents.Label {
                            text: dropdown.controller.formatSuggestionRegion(modelData)
                            font.pixelSize: 10
                            color: dropdown.theme.textMuted
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    PlasmaComponents.Label {
                        Layout.alignment: Qt.AlignVCenter
                        text: modelData.country_code || ""
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        color: dropdown.theme.accentCyan
                    }
                }

                MouseArea {
                    id: itemMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: dropdown.controller.selectLocation(modelData)
                }
            }
        }
    }
}

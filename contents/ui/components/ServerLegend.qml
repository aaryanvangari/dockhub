import QtQuick
import QtQuick.Layouts
import "../shared" as Shared
import "../IconNames.js" as IconNames
import org.kde.plasma.plasmoid
import "." as Components

Flickable {
    id: root

    property var summary
    readonly property int cardWidth: 132
    readonly property int cardSpacing: 8

    signal resourceSelected(string resource)

    Layout.fillWidth: true
    implicitHeight: cards.implicitHeight
    contentWidth: cards.width
    contentHeight: cards.height
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.HorizontalFlick

    Row {
        id: cards
        spacing: root.cardSpacing

        // Components.LegendCard {
        //     width: root.cardWidth
        //     interactive: false
        //     iconName: IconNames.container
        //     label: Shared.Strings.containersLabel
        //     value: root.summary ? root.summary.containers : 0
        // }
        Components.LegendCard {
            width: root.cardWidth
            iconName: IconNames.volume
            label: Shared.Strings.volumes
            value: root.summary ? root.summary.volumes : 0
            onActivated: root.resourceSelected("Volumes")
        }
        Components.LegendCard {
            width: root.cardWidth
            iconName: IconNames.image
            label: Shared.Strings.images
            value: root.summary ? root.summary.images : 0
            onActivated: root.resourceSelected("Images")
        }
        Components.LegendCard {
            width: root.cardWidth
            iconName: IconNames.network
            label: Shared.Strings.networks
            value: root.summary ? root.summary.networks : 0
            onActivated: root.resourceSelected("Networks")
        }
        Components.LegendCard {
            width: root.cardWidth
            iconName: IconNames.stack
            label: Shared.Strings.stacks
            value: root.summary ? root.summary.stacks : 0
            onActivated: root.resourceSelected("Stacks")
        }
        Components.LegendCard {
            width: root.cardWidth
            iconName: IconNames.events
            label: Shared.Strings.events24h
            value: root.summary ? root.summary.events : 0
            onActivated: root.resourceSelected("Events")
        }
    }
}

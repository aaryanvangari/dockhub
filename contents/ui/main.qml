import QtQuick
import "shared" as Shared
import "IconNames.js" as IconNames
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components 3.0 as PlasmaComponents
import org.kde.kquickcontrolsaddons as KQuickControlsAddons
import org.kde.kirigami as Kirigami
import "components" as Components
import OpenSquares.DockHub

PlasmoidItem {
    id: root
    Plasmoid.icon: IconNames.app
    property alias sharedClipboard: clipboard
    property alias sharedUnixSocketBridge: unixSocketBridge
    property alias sharedSshTunnelManager: sshTunnelManager
    property alias sharedContainerShellLauncher: containerShellLauncher

    // Tooltip data exposed from DashboardController
    property var tooltipData: page.tooltipData
    property bool tooltipDataLoaded: page.tooltipDataLoaded
    readonly property var compactBadgeStatuses: [
        Plasmoid.configuration.compactBadgeStat1Enabled ? (Plasmoid.configuration.compactBadgeStat1 || "running") : null,
        Plasmoid.configuration.compactBadgeStat2Enabled ? (Plasmoid.configuration.compactBadgeStat2 || "stopped") : null,
        Plasmoid.configuration.compactBadgeStat3Enabled ? (Plasmoid.configuration.compactBadgeStat3 || "all") : null
    ].filter(function(status) { return status !== null; })

    toolTipItem: Components.Tooltip {
        tooltipData: root.tooltipData
        dataLoaded: root.tooltipDataLoaded
        hasServers: page.servers.length > 0
    }

    UnixSocketBridge {
        id: unixSocketBridge
    }

    SshTunnelManager {
        id: sshTunnelManager
    
        onTunnelStarted: function(serverId, localUrl) {
            console.log("[DockHub SSH] Tunnel ready:", serverId, localUrl)
        }
    
        onTunnelFailed: function(serverId, error) {
            console.error("[DockHub SSH] Tunnel failed:", serverId, error)
        }
    
        onTunnelStopped: function(serverId) {
            console.log("[DockHub SSH] Tunnel stopped:", serverId)
        }
    
        onTunnelOutput: function(serverId, output) {
            console.log("[DockHub SSH]", serverId, output)
        }
    }

    ContainerShellLauncher {
        id: containerShellLauncher

        onShellError: function(httpStatus, message) {
            page.errorText = httpStatus === 403
                ? Shared.Strings.shellProxyAccessDenied
                : (message || Shared.Strings.shellAccessCheckFailed);
        }
    }

    KQuickControlsAddons.Clipboard {
        id: clipboard
    }

    // DashboardController lives at root level so tooltip data is available in compact mode.
    Components.DashboardController {
        id: page
        configuration: Plasmoid.configuration
        unixSocketBridge: root.sharedUnixSocketBridge
        sshTunnelManager: root.sharedSshTunnelManager
        clipboard: root.sharedClipboard
    }
    property var dashboardController: page

    compactRepresentation: Components.Compact {
        statuses: root.compactBadgeStatuses
        stats: root.tooltipData
        statsLoaded: root.tooltipDataLoaded
        badgeEnabled: Plasmoid.configuration.showCompactBadge
        badgeFontSize: Number(Plasmoid.configuration.compactBadgeFontSize || 9)
        iconName: IconNames.app
        onActivated: root.expanded = !root.expanded
    }

    fullRepresentation: Item {
        id: fullView
        Layout.minimumWidth: 460
        Layout.preferredWidth: 460
        Layout.minimumHeight: 600
        Layout.preferredHeight: 760
        implicitWidth: 460
        implicitHeight: 760

        RowLayout {
            id: topBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            height: Math.max(implicitHeight, Kirigami.Units.gridUnit * 2)
            PlasmaComponents.ToolButton {
                visible: page.selectedServer !== null
                icon.name: IconNames.back
                display: QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.text: page.detailKind !== "" && page.selectedResource !== "" ? Shared.Strings.backToServer : page.detailKind !== "" ? Shared.Strings.backToList : page.selectedResource !== "" ? Shared.Strings.backToServer : Shared.Strings.backToServers
                QQC2.ToolTip.visible: hovered
                onClicked: {
                    if (page.detailKind !== "") {
                        page.closeResourceDetail();
                        page.selectedResource = "";
                        page.selectedServer = null;
                        page.resourceError = "";
                        page.errorText = "";
                        page.noticeText = "";
                        page.refreshDashboard();
                    } else if (page.selectedResource !== "") {
                        page.selectedResource = "";
                        page.resourceError = "";
                        page.logsContainerId = "";
                        page.logsContainerName = "";
                        page.requestContainerSearch();
                        page.refreshContainers(true);
                    } else {
                        page.selectedServer = null;
                        page.errorText = "";
                        page.noticeText = "";
                        page.refreshDashboard();
                    }
                }
            }
            Kirigami.Heading {
                Layout.fillWidth: true
                level: 2
                text: page.detailKind !== ""
                    ? page.selectedServer.name
                    : page.selectedResource === "Logs"
                    ? "Logs → " + page.logsContainerName
                    : page.selectedResource !== ""
                        ? page.selectedServer.name + " · " + page.selectedResource
                        : page.selectedServer
                        ? page.selectedServer.name
                        : Shared.Strings.dockhub
                font.bold: true
                elide: Text.ElideRight
            }
            PlasmaComponents.ToolButton {
                icon.name: IconNames.refresh
                visible: page.selectedResource !== "Logs"
                display: QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.text: Shared.Strings.refresh
                QQC2.ToolTip.visible: hovered
                onClicked: {
                    if (page.detailKind !== "") {
                        if (page.detailKind === "Containers")
                            page.refreshContainerDetail();
                        else
                            page.refreshCurrentResource();
                    } else if (page.selectedResource !== "")
                        page.refreshCurrentResource();
                    else if (page.selectedServer)
                        page.refreshContainers(true);
                    else
                        page.refreshDashboard();
                }
            }
            PlasmaComponents.ToolButton {
                icon.name: IconNames.settings
                text: Shared.Strings.settings
                display: QQC2.AbstractButton.IconOnly
                onClicked: Plasmoid.internalAction("configure").trigger()
            }
        }
        RowLayout {
            id: detailBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: topBar.bottom
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            visible: page.detailKind !== ""
            PlasmaComponents.ToolButton {
                icon.name: IconNames.back
                display: QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.text: Shared.Strings.backToList
                QQC2.ToolTip.visible: hovered
                onClicked: page.closeResourceDetail()
            }
            Kirigami.Heading {
                Layout.fillWidth: true
                level: 2
                text: page.detailKind === "Containers"
                    ? Shared.Strings.containersLabel
                    : Shared.Strings.resourceName(page.detailKind)
                font.bold: true
                elide: Text.ElideRight
            }
        }
        ColumnLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: detailBar.visible ? detailBar.bottom : topBar.bottom
            anchors.bottom: parent.bottom
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            anchors.bottomMargin: 10
            anchors.topMargin: 10
            spacing: 10
            Kirigami.Heading {
                Layout.fillWidth: true
                visible: page.detailKind !== ""
                level: 2
                text: page.detailDisplayName()
                font.bold: true
                font.weight: Font.Black
                elide: Text.ElideRight
            }
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: page.selectedServer === null
                ListView {
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    model: page.servers
                    delegate: Components.ServerListItem {
                        controller: page
                        clipboard: root.sharedClipboard
                    }
                }
                PlasmaComponents.Label {
                    anchors.centerIn: parent
                    visible: page.servers.length === 0
                    text: Shared.Strings.noEnabledServersConfiguredOpenSettingsToAddOne
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: page.selectedServer !== null && page.selectedResource === "" && page.detailKind === ""
                Components.ServerLegend {
                    Layout.fillWidth: true
                    summary: page.serverSummary
                    onResourceSelected: resource => page.openResource(resource)
                }
                QQC2.TextField {
                    id: containerSearchField
                    Layout.fillWidth: true
                    text: page.containerSearchQuery
                    placeholderText: Shared.Strings.searchByNameImagePortOrIP
                    Accessible.name: Shared.Strings.searchByNameImagePortOrIP
                    onTextEdited: {
                        page.containerSearchQuery = text;
                        page.requestContainerSearch();
                    }
                }
                Connections {
                    target: page
                    function onContainerSearchQueryChanged() {
                        if (containerSearchField.text !== page.containerSearchQuery)
                            containerSearchField.text = page.containerSearchQuery;
                    }
                }
                Item {
                    id: containerArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Column {
                    anchors.fill: parent
                    ListView {
                        id: containerList
                        width: parent.width
                        height: parent.height - (pagination.visible ? pagination.implicitHeight : 0)
                        clip: true
                        spacing: 2
                        model: page.filteredContainers
                        function updatePageSize() {
                            const firstItem = count > 0 ? itemAtIndex(0) : null;
                            if (firstItem && firstItem.height > 0)
                                page.setPageSize(height, firstItem.height);
                        }
                        onHeightChanged: Qt.callLater(updatePageSize)
                        onWidthChanged: Qt.callLater(updatePageSize)
                        onCountChanged: Qt.callLater(updatePageSize)
                        delegate: Item {
                            id: containerDelegate
                            required property var modelData
                            readonly property var displayData: page.containerById(modelData.Id) || modelData
                            Component.onCompleted: Qt.callLater(containerList.updatePageSize)
                            onHeightChanged: {
                                if (height > 0 && page.itemsPerPage === 1)
                                    Qt.callLater(containerList.updatePageSize);
                            }
                            width: ListView.view ? ListView.view.width : parent.width
                            implicitHeight: page.configuration.containerLayout === 1 ? modernItem.implicitHeight : standardItem.implicitHeight
                            height: implicitHeight
                            Components.ContainerListItemModern {
                                id: modernItem
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                visible: page.configuration.containerLayout === 1
                                modelData: containerDelegate.displayData
                                controller: page
                                clipboard: root.sharedClipboard
                                shellLauncher: root.sharedContainerShellLauncher
                                onClicked: page.openContainerDetail(containerDelegate.displayData)
                            }
                            Components.ContainerListItem {
                                id: standardItem
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                visible: page.configuration.containerLayout !== 1
                                modelData: containerDelegate.displayData
                                controller: page
                                clipboard: root.sharedClipboard
                                shellLauncher: root.sharedContainerShellLauncher
                                onClicked: page.openContainerDetail(containerDelegate.displayData)
                            }
                        }
                    }
                    Components.PaginationControl {
                        id: pagination
                        width: parent.width
                        itemCount: dashboardController.filteredContainerCount
                        page: dashboardController.currentPage
                        pageSize: dashboardController.itemsPerPage
                        onPageChange: requestedPage => dashboardController.goToPage(requestedPage)
                    }
                    }
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        visible: page.containers.length > 0 && page.filteredContainers.length === 0
                        text: Shared.Strings.noMatchingContainers
                    }
                }
            }
            Components.ResourceItemsPage {
                Layout.fillWidth: true
                Layout.fillHeight: true
            
                controller: page
                clipboard: root.sharedClipboard
                unixSocketBridge: root.sharedUnixSocketBridge
                shellLauncher: root.sharedContainerShellLauncher
            }
            Loader {
                id: detailLoader
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: page.detailKind !== ""
                active: visible
                source: ""
                onLoaded: {
                    item.modelData = Qt.binding(function() { return page.currentDetailItem() || ({}); });
                }
            }
            Connections {
                target: page
                function onDetailKindChanged() {
                    if (page.detailKind === "") {
                        detailLoader.source = "";
                        return;
                    }
                    const paths = {
                        Containers: "components/ContainerDetail.qml",
                        Networks: "components/NetworkDetail.qml",
                        Images: "components/ImageDetail.qml",
                        Volumes: "components/VolumeDetail.qml",
                        Stacks: "components/StackDetail.qml"
                    };
                    const initialProperties = {
                        controller: page,
                        modelData: page.currentDetailItem() || ({}),
                        clipboard: root.sharedClipboard
                    };
                    if (page.detailKind === "Containers")
                        initialProperties.fullPage = true;
                    if (page.detailKind === "Stacks")
                        initialProperties.shellLauncher = root.sharedContainerShellLauncher;
                    detailLoader.setSource(paths[page.detailKind], initialProperties);
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                visible: page.errorText !== "" || (page.noticeText !== "" && page.selectedResource !== "Logs")
                spacing: 2
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
                }
                RowLayout {
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: page.errorText || page.noticeText
                        color: page.errorText ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                        font.bold: true
                        font.pointSize: Math.min(8, Kirigami.Theme.defaultFont.pointSize)
                        wrapMode: Text.Wrap
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: IconNames.copy
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.copy
                        QQC2.ToolTip.visible: hovered
                        Accessible.name: Shared.Strings.copy
                        onClicked: root.sharedClipboard.content = page.errorText || page.noticeText
                    }
                    PlasmaComponents.ToolButton {
                        icon.name: IconNames.close
                        display: QQC2.AbstractButton.IconOnly
                        QQC2.ToolTip.text: Shared.Strings.dismissMessage
                        QQC2.ToolTip.visible: hovered
                        Accessible.name: Shared.Strings.dismissMessage
                        onClicked: {
                            page.errorText = "";
                            page.noticeText = "";
                        }
                    }
                }
            }
        }
    }
}

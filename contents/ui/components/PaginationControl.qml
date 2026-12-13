import QtQuick
import QtQuick.Layouts
import "../shared" as Shared
import "../IconNames.js" as IconNames
import QtQuick.Controls as QQC2
import org.kde.plasma.components 3.0 as PlasmaComponents

RowLayout {
    id: paginationControl

    property int itemCount: 0
    property int page: 0
    property int pageSize: 10
    signal pageChange(int page)

    readonly property int pageCount: pageSize > 0 ? Math.ceil(itemCount / pageSize) : 0
    readonly property int currentPage: Math.max(0, Math.min(page, pageCount - 1))
    readonly property int visiblePageCount: Math.min(5, pageCount)
    readonly property int firstVisiblePage: Math.max(0, Math.min(currentPage - 2, pageCount - visiblePageCount))

    visible: pageSize > 0 && itemCount > pageSize
    Layout.fillWidth: true

    PlasmaComponents.Label {
        text: Shared.Strings.pageInfo(Math.min((paginationControl.currentPage + 1) * paginationControl.pageSize, paginationControl.itemCount), paginationControl.itemCount, paginationControl.currentPage + 1, paginationControl.pageCount)
        opacity: 0.7
        font.pixelSize: 10
    }

    Item {
        Layout.fillWidth: true
    }

    PlasmaComponents.ToolButton {
        icon.name: IconNames.firstPage
        enabled: paginationControl.currentPage > 0
        onClicked: paginationControl.pageChange(0)
        Accessible.name: Shared.Strings.firstPage
        QQC2.ToolTip.text: Shared.Strings.firstPage
        QQC2.ToolTip.visible: hovered && paginationControl.currentPage > 0
    }

    PlasmaComponents.ToolButton {
        icon.name: IconNames.back
        enabled: paginationControl.currentPage > 0
        onClicked: paginationControl.pageChange(paginationControl.currentPage - 1)
        Accessible.name: Shared.Strings.previous
    }

    Repeater {
        model: paginationControl.visiblePageCount

        PlasmaComponents.ToolButton {
            required property int index

            text: String(paginationControl.firstVisiblePage + index + 1)
            checkable: true
            checked: paginationControl.firstVisiblePage + index === paginationControl.currentPage
            Accessible.name: Shared.Strings.pageText(paginationControl.firstVisiblePage + index + 1, paginationControl.pageCount)
            onClicked: paginationControl.pageChange(paginationControl.firstVisiblePage + index)
        }
    }

    PlasmaComponents.ToolButton {
        icon.name: IconNames.next
        enabled: paginationControl.currentPage < paginationControl.pageCount - 1
        onClicked: paginationControl.pageChange(paginationControl.currentPage + 1)
        Accessible.name: Shared.Strings.next
    }

    PlasmaComponents.ToolButton {
        icon.name: IconNames.lastPage
        enabled: paginationControl.currentPage < paginationControl.pageCount - 1
        onClicked: paginationControl.pageChange(paginationControl.pageCount - 1)
        Accessible.name: Shared.Strings.lastPage
        QQC2.ToolTip.text: Shared.Strings.lastPage
        QQC2.ToolTip.visible: hovered && paginationControl.currentPage < paginationControl.pageCount - 1
    }
}

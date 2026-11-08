import QtQuick

import QtQuick.Window

import Agent



Window {

    id: host



    property Item viewportRoot

    property Window backgroundWindow

    property var quickEditContextRef

    property var placePopupXY: function(w, h) {

        if (!viewportRoot) return Qt.point(0, 0)

        var origin = viewportRoot.mapToGlobal(0, 0)

        return Qt.point(origin.x + (viewportRoot.width - w) / 2,

                        origin.y + viewportRoot.height - h)

    }

    property alias pendingSelectionAreaChip: popup.pendingSelectionAreaChip

    property alias selectionAreaTopGlobalY: popup.selectionAreaTopGlobalY

    property alias selectionAreaBottomGlobalY: popup.selectionAreaBottomGlobalY



    signal selectionAreaChipConsumed(string requestId)

    signal inputWindowActivationRequested()



    width: popup.width

    height: popup.height + popup.mentionPanelTopInset

    color: "transparent"

    flags: Qt.FramelessWindowHint | Qt.Window

    transientParent: backgroundWindow

    visible: !!quickEditContextRef

        && !!quickEditContextRef.popupAnchorFollowsCanvasSegment



    property point _xyGlobal: visible ? placePopupXY(popup.width, popup.height) : Qt.point(0, 0)

    x: _xyGlobal.x

    y: _xyGlobal.y - popup.mentionPanelTopInset



    onVisibleChanged: {

        if (visible) {

            raise()

        }

    }



    QuickEditInputPopup {

        id: popup

        y: popup.mentionPanelTopInset

        atInteractionEnterSource: "selected_area"

        mentionPanelWindowPaddingEnabled: true

        visible: host.visible

        dropdownPlacementViewport: host.contentItem

        dropdownPlacementVisibleRect: Qt.rect(0, 0, host.width, host.height)



        onInputWindowActivationRequested: {

            host.requestActivate()

            host.raise()

        }

        onSelectionAreaChipConsumed: function(requestId) {

            host.selectionAreaChipConsumed(requestId)

        }

    }

}



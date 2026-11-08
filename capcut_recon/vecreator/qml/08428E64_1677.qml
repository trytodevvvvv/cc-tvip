import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

QUINewTreeClipView {

    id: root

    anchors.fill: parent

    property bool topRectVisible: true

    property var curSelectItemKeys: []

    signal cellTextClicked(var cellKey)

    signal expandItem(bool expand, string key)



    onViewModelChanged: {

        viewModel.treeView = root.treeView

    }



    Connections {

       target: viewModel



       function onCurSelectedItemKeys(keys) {

           if(curSelectItemKeys !== keys) {

               curSelectItemKeys = keys

           }

       }

       

       function onMarkerClicked(expand, key) {

           expandItem(expand, key)

       }

    }



    Connections {

       target: viewModel



       function onCellTextClicked(cellKey) {

           cellTextClicked(cellKey)

       }

    }



    color: LVColor.Clear

    allowEmptySelected: false

    selection: NoneSelection

    markerShowed: false

    indentationMarkerFollowsCell: false

    indentationPerLevel: 0

    verticalScrollbarVisible: true

    itemSpacing: 8

    treeViewTopMargin: 12

    treeViewBottomMargin: 12



    Rectangle {

        anchors {

            top: parent.top

            left:parent.left

            right:parent.right

        }

        visible: root.topRectVisible

        height:12

        gradient: Gradient {

            GradientStop { position: 0.0; color: LVColor.Enable_New_Color_Table ? LVColor.Fill_Background_Level3 : "#FF252528" }

            GradientStop { position: 1.0; color: LVColor.Enable_New_Color_Table ? LVColor.Fill_Background_Level3 : "#00252528" }

        }

    }

}



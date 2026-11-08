import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI



import VECreator

import GeneralBizUI



Rectangle {

    id: root

    property bool __focusable: true

    Accessible.name: VEQmlHelper.GetResourcesPanelIDName("" ,this) + viewModel !== null ? viewModel.title : ""

    Text {

        Accessible.description: parent.Accessible.name

    }

    radius: 4

    color: (viewModel?.selected ?? false) ? LVColor.Black5_Btn_Level2

                                          : isHover ? LVColor.Alpha4W_Btn_Level2 : LVColor.Clear



    property VETreeCellViewModel viewModel: null

    property bool isHover: false

    // property ToolTip toolTip: null [UNUSED]

    // property bool showTooltip: viewModel ? viewModel.showTooltips : false [UNUSED]



    anchors {

        top: parent ? parent.top : undefined

        bottom: parent ? parent.bottom : undefined

        left: parent ? parent.left : undefined

        leftMargin: 8

        right: parent ? parent.right : undefined

        rightMargin: 8

    }



    MouseArea {

        id: mouseArea

        anchors.fill: parent

        hoverEnabled : true

        propagateComposedEvents: !LVSystemInfo.isMobile



        onClicked: {

            if (viewModel) {

                viewModel.cellTextClicked()

            }

            mouse.accepted = false

        }



        onEntered: {

            root.isHover = true

        }

        onExited: {

            root.isHover = false

        }



        LVToolTip {

            id: tipWin

            anchors.fill: parent

            needClickEvent: true

            visible: cellTitleLabel.truncated

            text: cellTitleLabel.text



            onVisibleChanged:{

                if(visible) {

                    root.isHover = Qt.binding(function() {

                        return tipWin.hovered

                    })

                }

            }

            onClicked:{

                if (viewModel) {

                    viewModel.cellTextClicked()

                }

            }

        }

    }



    Rectangle {

        id: blueDot

        anchors {

            right: parent.right

            rightMargin: 3

            verticalCenter: parent.verticalCenter

        }

        color: LVColor.Brand_Primary_Default

        width: 6

        height: 6

        radius: 3

        visible: root.viewModel !== null ? root.viewModel.showBlueDot : false

    }



    onIsHoverChanged: {

        console.log("subcell isHoverChanged:",tipWin.hovered, root.isHover)

        root.color = root.isHover ? LVColor.Black5_Btn_Level2 : LVColor.Clear

    }



    Text {

        id: cellTitleLabel

        Accessible.name: "VETreeSubCellItem:" + (viewModel !== null ? viewModel.title : "")

        Accessible.description: "VETreeSubCellItem:" + (viewModel !== null ? viewModel.title : "")

        font: LVFont.SubtitleSemibold11

        color: viewModel !== null ? (viewModel.selected ? LVColor.Brand_Primary_Default : LVColor.Text_Primary) : LVColor.Clear

        verticalAlignment: Text.AlignVCenter

        text: viewModel !== null ? viewModel.title : ""

        maximumLineCount: 1

        textFormat: Text.PlainText

        elide: Text.ElideRight

        width: CAPCUT ? 92 : 68

        anchors {

            top: parent ? parent.top : undefined

            topMargin: (root.height - cellTitleLabel.height) / 2

            left: parent ? parent.left : undefined

            leftMargin: 8

            right: parent ? parent.right : undefined

        }

    }

}



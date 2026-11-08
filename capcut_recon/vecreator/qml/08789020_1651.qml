rimport QtQuick

import FusionUI

import MaterialPanel

import "../base/effect" as BaseEffect



BaseEffect.OnlineEffectItemView {

    id: root



    property AIFontItemModel itemModel: null

    baseViewModel: AIFontItemViewModel {}



    width: 86

    height: 86

    downloadable: true

    importBtnVisible: true

    favbtnVisible: false

    useStaticCover: true

    itemDragEnabled: baseViewModel && baseViewModel.downloaded



    onPrepareForReuse: itemModel = null



    Rectangle {

        id: deleteButton

        z: 100

        anchors {

            top: parent.top

            right: parent.right

            margins: 4

        }

        width: 18

        height: 18

        radius: width / 2

        color: LVColor.Alpha50B_Black_05

        visible: !LVSystemInfo.isIOS && (root.hovered || deleteHoverHandler.hovered) && root.itemModel



        HoverHandler {

            id: deleteHoverHandler

        }



        Image {

            anchors.centerIn: parent

            width: 18

            height: 18

            source: //deleteHoverHandler.hovered

                    //? "qrc:/MaterialPanel/resource/ai_generate/ai_generate_delete_hover.svg":

                    "qrc:/MaterialPanel/resource/ai_generate/ai_generate_delete.svg"

            sourceSize: Qt.size(width, height)

            fillMode: Image.Pad

        }



        MouseArea {

            id: deleteMouse

            anchors.fill: parent

            hoverEnabled: false

            onClicked: (mouse) => {

                mouse.accepted = true

                root.itemModel.requestDelete()

            }

        }

    }

}



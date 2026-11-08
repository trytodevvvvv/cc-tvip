import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import VECreator



import GeneralBizUI

TCPanelGroup {

    id: root



    property PanelKeyframeMgr keyframeMgr: null



    property SubtitleAnimGroup model: null



    property SubtitleAnimModel animModel: null



    property bool residentGroup: model ? model.residentGroup : false



    property bool isVisible: model ? model.enable : false



    readonly property real rowHeight: 22

    readonly property real rowSlideHeight: 48

    readonly property real rowSpacing: 16



    signal groupReset();



    function addItem(item) {

        animModel.addAnimItem(item);

    }



    // Update value

    function updateItem(item, value, record) {

        console.log("SubtitleFilling::onSelectIndexChanged - updateItem, value= ", value);

        animModel.updateAnimItem(item, value, record);

    }



    function resetItem(item) {

        animModel.resetAnimItem(item)

    }



    // Delete items

    function deleteItem(item) {

        animModel.deleteAnimItem(item)

    }



    width: parent.width



    visible: isVisible



    useReset: true

    useKeyFrame: model ? model.userKeyFrame : false

    enabled: true

    checked: true

    useCheck: false



    materialID: "CaptionAnimKeyframeID"

    keyFrameEnabled: root.animModel.keyframeEnable

    parentViewModel : keyframeMgr

    propertyTypeGroup: []



    Connections {

        target: model

        function onValueChanged() {

            let arr = []

            let items = root.model.animItems();

            for (let i=0; i<items.length; i++) {

                let item = items[i]

                if (item.enable) {

                    arr.push(item.animType)

                }

            }

            root.propertyTypeGroup = arr

        }

    }



    Connections {

        target: root.animModel



        function onAnimationModelAdded() {

            if(!root.residentGroup) {

                return;

            }



            let items = root.model.animItems();

            for(let i=0; i<items.length; i++) {

                root.animModel.addAnimItem(items[i]);

            }

        }

    }

    

    onResetBtnClicked: {

        animModel.resetAnimGroup(root.model);

        groupReset();

    }



    // / Newly added Group Delete button to delete the entire Group animation

    extraComponent: QUIButton {

        id: groupDeleteButton

        iconWidth: 22

        iconHeight: 22

        visible: root.isVisible && !root.residentGroup

        showTooltip: groupDeleteButton.hovered

        toolTips: i18n.tr("pc_delete")

        color: LVColor.Clear

        activedMaskColor: LVColor.Clear

        disabledMaskColor: LVColor.Clear

        iconSourceSize: Qt.size(iconWidth, iconHeight)

        defaultIconSource: "qrc:/FunctionPanel/resources/caption_delete.svg"

        disabledIconSource: "qrc:/FunctionPanel/resources/caption_delete_disable.svg"



        MouseArea {

            anchors.fill: parent

            hoverEnabled: true

            cursorShape: Qt.PointingHandCursor



            onClicked: {

                 root.animModel.deleteAnimGroup(root.model);

            }

        }

    }

}



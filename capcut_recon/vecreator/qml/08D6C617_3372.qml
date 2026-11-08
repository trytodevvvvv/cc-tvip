*import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import Player

import Purchase



import VECreator

import GeneralBizUI

PanelSettingsGroup {

    id: mainGroup

    property alias groupModel: selectItems.model

    property alias showFaceModeSelector: faceModeSelector.visible

    property int groupId: -1

    property string subcategory: selectItems.subcategoryName

    //title: ""

    useReset: true

    useKeyFrame: false

    alignKeyFrame: false

    collapsed: false

    checked : viewModel.IsEffectGroupChecked(groupId)

    dataHeight: contentColumnSubSection.implicitHeight



    function updateChecked(){

        checked = viewModel.IsEffectGroupChecked(groupId)

    }



    onResetBtnClicked: {

        viewModel.ResetEffectGroup(groupId)

    }



    onCheckBtnClicked: {

        viewModel.SetEffectGroupChecked(groupId, !checked)

    }

    Component.onCompleted: {

        viewModel.effectGroupCheckedChanged.connect(updateChecked)

        root.syncFaceModelIndex.connect(function(){

            faceModeSelector.comboxIndex = root.faceModeIndex

        })

    }

    Column {

        id: contentColumnSubSection

        spacing: root.sliderSpacing

        width: parent.width



        enabled: parent.checked



        // Face mode

        Item {

            id: faceModeSelector



            property alias comboxIndex: comboxFaceMode.selectedIndex

            height: comboxFaceMode.visible ? comboxFaceMode.height : 0

            width: parent.width

            //visible: false







            VEComboBox {

                id: comboxFaceMode

                property bool __focusable: true

                items: viewModel.faceModeList

                            

                visible: !viewModel.newUI

                height: root.rowHeight



                anchors.verticalCenter: parent.verticalCenter

                anchors.left: parent.left

                //anchors.leftMargin: 4

                anchors.right: parent.right

                anchors.rightMargin: 4



                //selectedIndex: root.faceModeIndex



                opacity: enabled ? 1 : 0.6



                onSelectIndexChanged : {

                    viewModel.SetFaceModeTypeIndex(selectedIndex)

                }



                enabled: viewModel.beautyGroupEnabled && !viewModel.isMultiSelect

                showConstantText: viewModel.isMultiSelect

                constantText: VECContext.copywritingABTest() ? i18n.tr("pc_new_group"):i18n.tr("pc_global_mode")

            }

            Connections{

                target: root

                function onHideAllPopup(){

                    comboxFaceMode.closePopup()

                }

            }

        }

        

        y: parent.dataY

        VideoAutoBeautySelectItemsView{

            id: selectItems

            model: mainGroup.groupModel

            width: parent.width



            onSelectedIndexChanged: {

                viewModel.click_figure_subcategory_burried(mainGroup.groupId, selectItems.subcategoryName);

            }

        }

        Repeater  {

            model: selectItems.datas

            delegate: effectItemDelegate

        }

    }

}



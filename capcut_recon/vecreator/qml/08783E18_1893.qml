dimport QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator



Item {

    id: root

    property TextCreateAndPresetPanelViewModel baseViewModel:  null

    anchors.fill:parent

    property bool mediaCapitalOpt: false 



    LVCommonCollectionPanel {

        id: textCreateAndPreset

        panelControl: baseViewModel.getCollectionControl()

        anchors.fill:parent

        needShowSectionHeader: {

            if (root.mediaCapitalOpt ) {

                if (baseViewModel.createAndPresetMode == TextCreateAndPresetPanelViewModel.OnlyPersonalPreset) {

                    return false

                }

                else {

                    return baseViewModel.enableTextCreateMaterialPanelOpt()

                }

            }

            else {

                return true

            }

        }

        preLinkText: i18n.tr("pc_materiallib_mine_presets_none")

        defaultNoDataIconPath: "qrc:/MaterialPanel/resource/Base/presets_empty_icon.svg"

        enableMultiSelect: {

            if (root.mediaCapitalOpt) {

                if (!baseViewModel.enableTextCreateMaterialPanelOpt()) {

                    if (baseViewModel.createAndPresetMode == TextCreateAndPresetPanelViewModel.OnlyCreate) {

                        return false // The media experimental group does not have a hit text creation single new text, and does not support multiple selections.

                    }

                }

            }

            return true

            

        }

        headerExtraMargin: 4

        sectionBottomInset: 18



        Component.onCompleted: {

            updateLayout(panelControl.getLayout())

        }

    }



    onVisibleChanged: {

        if (visible && baseViewModel) {

            baseViewModel.trackingCreateFromTextEntranceShow()

        }

    }



}



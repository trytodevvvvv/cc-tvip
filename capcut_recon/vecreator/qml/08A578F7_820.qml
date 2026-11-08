3import QtQuick

import FunctionPanel

import VECreator



PanelSettingCommonViewContentItem {

    id: root



    // [cjh todo] The existing implementation of motion tracking does not seem to require ViewModel binding, so it will not be processed first

    //property var viewModel: DraftInspectorStickerTrackingViewModel{}



    useInternalFlickable: true



    embeddedControlBarView: {

        if (!visible || !trackSettingView.isShowControlBar) {

            return null

        }

        

        return trackSettingView.controlBarContainer

    }



    TrackerSettingsBaseView {

        id: trackSettingView



        anchors.fill: parent



        isCustomControlBar: false

        // enabledEntrance: !root.viewModel.isContainAiAvadar [cjh todo] How to bind this property of the global

    }

}



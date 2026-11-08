import QtQuick

import FunctionPanel

import VECreator



PanelSettingCommonViewContentItem {

    id: root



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

    }

}





5import QtQuick 2.15

import VECreator

import GeneralBiz

import GeneralBizUI



import MaterialPanel



import FusionUI

// Commercial switches

VENewFilterBtn {

    id: avaliableSwitchBtn

    visible: canShow

    property bool enableSimilarMusic: true // Cured

    property string onlyAvailiableTip: enableSimilarMusic ? i18n.tr("douyin_collect_filter") : i18n.tr("pc_music_available_show")



    model: [i18n.tr("pc_all"), onlyAvailiableTip]

    onlyShowIcon: true

    defaultBGColor: LVColor.Clear

    property var viewModel: null

    property bool canShow: true



    Binding on selectedIndex {

        value: viewModel?.onlyShowAvaliable ?? 0

    }



    // Copyright can be changed, triggering interface

    function updateAvaliableType(viewModel, need_track = true) {

        console.log("updateAvaliableType", viewModel?.onlyShowAvaliable, viewModel)

        if (!viewModel) return



        // 0: All; 1: Copyright is available

        if (viewModel?.onlyShowAvaliable !== undefined) {

            viewModel.toggleOnlyShowAvaliableMusic(selectedIndex === 1)

            console.log("updateAvaliableType", viewModel.onlyShowAvaliable, selectedIndex)

        }

    }



    // Option toggle

    onSelectedIndexChanged: {

        updateAvaliableType(viewModel)

        setIconSource(false)

    }

}



import QtQml.Models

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

Loader {

    id: root



    property var deepLinkKey: undefined

    property int groupId: 0

    property string title: ""

    property bool showFaceModeSelector: false

    property string recommendKey: ""

    property var groupModel

    property bool checked: contentReady && item.checked

    property bool collapsed: contentReady && item.collapsed



    property bool contentReady: status === Loader.Ready && sourceComponent !== loadingComponent

    readonly property real loadingLoaderHeight: 180



    sourceComponent: loadingComponent

    

    property bool isLoading: false



    active: true

    asynchronous: false



    height: loadingLoaderHeight

    width: parent.width



    signal resetBtnClicked



    function showLoading() {

        if(isLoading) return

        sourceComponent = null

        sourceComponent = loadingComponent

    }



    onLoaded: {

        if(loadingComponent == sourceComponent) return

        item.groupId = root.groupId

        item.isMix = viewModel.IsEffectGroupCheckMixed(item.groupId)

        viewModel.isMultiSelectChanged.connect(function(){

            item.isMix = viewModel.IsEffectGroupCheckMixed(item.groupId)

        })

        isLoading = true

        checkComponetLoaded(root.recommendKey)

        viewModel.onLoadComponetForRecommend(root.recommendKey)



        item.groupModel = root.groupModel

        item.deepLinkKey = root.deepLinkKey

        item.resetBtnClicked.connect(function(){root.resetBtnClicked()})

        item.showFaceModeSelector = root.showFaceModeSelector

        item.title = root.title

    }

    



    // Loading UI, displayed by default

    Component {

        id: loadingComponent

        VideoAutoBeautyLoadingView {}

    }

}



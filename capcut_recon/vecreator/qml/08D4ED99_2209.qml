import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import GeneralBizUI



import VECreator



PanelSettingsGroup {

    id: root

    property real rowHeight: 22

    property real rowSpacing: 16

    property bool useExternalViewModel: false

    //property VideoAiAvatarMaskSettingViewModel viewModel: useExternalViewModel ? (null : VideoAiAvatarMaskSettingViewModel{};)

    

    property real margin: 12

    property color headerTextColor : LVColor.Text_Primary

    property color contentTextColor : LVColor.White00

    property alias realHeight: maskingContainer.height

    collapsed: true

    anchors {

        top: parent.top

        left: parent.left

        leftMargin: 12

        right: parent.right

        rightMargin: 12

    }



    useReset: false

    useKeyFrame: false

    alignKeyFrame: false

    useCheck: false

    title: i18n.tr("pc_digital_scene")



    property real loadingHeight: 140

    property VideoAiAvatarMaskSettingViewModel viewModel: null

    property bool panelLoading: root.viewModel && root.viewModel.loadStatus === VEEffectCollectionViewModel.Loading

    property bool panelLoadError: root.viewModel && root.viewModel.loadStatus === VEEffectCollectionViewModel.LoadError

    property bool panelLoadSuccess: root.viewModel && root.viewModel.loadStatus == VEEffectCollectionViewModel.LoadSuccess

    property bool inited: false



    width: parent.width

    dataHeight: maskingContainer.height//+ maskingContainer.anchors.topMargin



    Item {

        id: maskingContainer

        anchors.topMargin: 30

        anchors.top: parent.top

        anchors.left: parent.left

        width: parent.width

        height: root.panelLoadSuccess? (gridView.realContentHeight + anchors.topMargin) : root.loadingHeight

        visible: true

        VECollectionView {

            id: gridView

            anchors.fill: parent

            interactive: false

            acceptMouseWheel: false

            enableScroll: false

            emptyString: i18n.tr("pc_commercial_placeholder_sound")  // 

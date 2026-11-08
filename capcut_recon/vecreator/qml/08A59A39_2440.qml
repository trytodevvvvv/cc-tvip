import QtQml.Models

import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import FunctionPanel



import VECreator

PanelSettingBaseView {

    id: root



    ListModel { id: model }

    Component.onCompleted: {

        model.append({name:i18n.tr("pc_plugin_effects"), customIndex: 0, statKey: 'plugin_effect'})

    }

    tabModel: model

    contentViewHeight: viewPortHeight

    controlBarVisible: false

    categoryName: "plugin_effect"



    readonly property real leftMargin: 12

    readonly property real rightMargin: 12

    readonly property real topMargin: 16

    readonly property real bottomMargin: 16

    readonly property real rowHeight: 22

    readonly property real columnSpacing: 12

    readonly property real column1Width: 44

    readonly property color textColor: LVColor.Text_Primary

    readonly property real controlBarHeight: 36



    property PluginEffectSettingViewModel viewModel: baseViewModel

    

    onViewModelChanged: {

        if (viewModel) {

            webview.pluginId = viewModel.pluginId;

            webview.pluginVersion = viewModel.pluginVersion;

            webview.scene = viewModel.scene;

            webview.materialID = viewModel.materialID;

            webview.reload();

        }

    }

    

    Connections {

        target: viewModel

        function onIsMultiSelectChanged() {

            if (root.viewModel) {

                webview.pluginId = root.viewModel.pluginId;

                webview.pluginVersion = root.viewModel.pluginVersion;

                webview.scene = root.viewModel.scene;

                webview.materialID = root.viewModel.materialID;

                webview.reload();

            }

        }

    }

    

    contentView: Item {

        id: panelView

        height: parent.height - root.topMargin - root.bottomMargin - controlRect.height

        width: parent.width - root.leftMargin - root.rightMargin

        anchors {

            fill: parent

            leftMargin: root.leftMargin

            rightMargin: root.rightMargin

            topMargin: root.topMargin

            bottomMargin: root.controlBarHeight

        }

        visible: (root.curSelectedItem !== null) && (root.curSelectedItem.customIndex === 0)

        

        PluginApplicationContainer {

            id: webview

            anchors {

                fill: parent

            }

        }

        

    }

}



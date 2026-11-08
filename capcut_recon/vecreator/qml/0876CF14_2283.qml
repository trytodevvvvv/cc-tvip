import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import FeedFlow

import FusionUI

import  MaterialPanel



import VECreator

import GeneralBizUI

import GeneralBiz



Item {

    id: root



    property var currentPageContext: null

    property var currentPageControl: null

    property string curSelectItemKey: ""



    property bool isMySelfTemplate: root.currentPageContext.templatePageType == TemplatePageContext.TemplatePageType.MySelf

    property bool isPersonalTemplate: root.curSelectItemKey == "personal_template"

    property bool isGroupTemplate: root.curSelectItemKey == "group_template"



    onCurrentPageContextChanged: {

        if (root.currentPageContext) {

            menuBar.switchGroup(root.currentPageContext.groupId);

        }

    }

    visible: isMySelfTemplate && (isPersonalTemplate || isGroupTemplate)

    height: 22

    anchors{

        top: parent.top

        topMargin: 12

        left: parent.left

        leftMargin: 12

        right: parent.right

        rightMargin: 12

    }



    Row {

        spacing: 2

        anchors.fill: parent

        visible: root.isPersonalTemplate

        Text {

            text: i18n.tr("pc_cloud_template_use_tag_personal")

            color: LVColor.Text_Primary

            font: LVFont.SubtitleRegular11

            anchors.verticalCenter: parent.verticalCenter

        }

        VEHelpButton {

            tipText: i18n.tr("pc_cloud_edit_template_personal_tips")

            anchors.verticalCenter: parent.verticalCenter

        }

    }



    BrandMaterialMenuBar {

        id: menuBar

        visible: root.isGroupTemplate

        z: 9999

        isShowSimplify: true

        isOnlyShowGroup: true

        groupViewModel: BrandKitManager.supportGroupTemplateTeamDataList()

        getTeamId: function(index, isAddPerosonalSpace) {

            return BrandKitManager.getGroupTemplateTeamId(index, isAddPerosonalSpace)

        }

        buriedPointGroupSwitchEventSend: function(selectedIndex, index, isAddPerosonalSpace) {

            return

        }

        onReloadData: function(groupId, isClear) {

            root.currentPageContext.groupId = groupId;

            root.currentPageControl.reloadTabDataWithGroup()

        }

    }

}



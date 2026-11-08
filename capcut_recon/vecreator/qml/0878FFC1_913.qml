import QtQuick

import GeneralBiz

import FeedFlow

import FusionUI

import MaterialPanel



import VECreator

import GeneralBizUI



import HomeScene

Item {

	id: root



	anchors.fill: parent

    property bool marketingTemplateEnabled: HomePageViewModel.marketingTemplateEnabled

    property bool newPanel: root.marketingTemplateEnabled && !appContext.isEnterpriseEdition



	Loader {

        id: oldTemplateInspector

        anchors.fill: parent

        active: !root.newPanel

        sourceComponent: MediaOptOldTemplateInspector {

            width: parent.width

            height: parent.height

        }

    }



    Loader {

        id: newTemplateInspector

        anchors.fill: parent

        active: root.newPanel

        // New panel level

        sourceComponent: MediaOptNewTemplateInspector {

            width: parent.width

            height: parent.height

        }

    }

}

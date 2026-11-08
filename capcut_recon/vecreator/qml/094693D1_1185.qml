import QtQuick

import QtQuick.Controls

import QtQuick.Shapes

import FusionUI

import VECreator

import ArticleVideo

import AigcService



import GeneralBizUI

Item {

    id: root

    property AiPromptFormViewModel baseViewModel: null

    anchors {

        topMargin: 12

        rightMargin: 5

        leftMargin: 16

        bottomMargin: 12

    }



    signal scriptContentChanged()

    property alias validRequestInput: scriptTheme.validRequestInput



    VEFlickable {

        id: flickSurface

        flickableDirection: Flickable.VerticalFlick

        boundsBehavior: Flickable.StopAtBounds

        anchors.fill: parent

        contentWidth: parent.width

        contentHeight: scriptTheme.height

        AiScriptTheme {

            id: scriptTheme

            verticalOrientation: true

            width: parent.width - (16 - 5)    // Scroll bars occupy 6 (5, 6, 5)

            aiPromptFormViewModel: root.baseViewModel ? root.baseViewModel : null

            onScriptContentChanged: root.scriptContentChanged()

            onValidRequestInputChanged: (val) => {

                root.validRequestInputChanged(val)

            }

        }

    }

}



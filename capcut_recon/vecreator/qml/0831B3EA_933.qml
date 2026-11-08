import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import GeneralBizUI



import VECreator

import PersonalPage



ResourceInfoView {

    id: root

    property CoverBaseMapSelfDefineInfoViewModel viewModel: null

    baseViewModel: viewModel

    importBtnVisible: false

    width: 86

    height: 86

    contentView: Item {

        id: borderRectangle

        anchors.fill: parent

        Image {

            id: colorIcon

            source: "qrc:/FunctionPanel/resources/Video/rainbow.png"

            anchors.fill: parent

            layer.enabled: true

            layer.effect: OpacityMask {

                maskSource: Rectangle {

                    width: colorIcon.width

                    height: colorIcon.height

                    radius: 8

                }

            }

       }

    }

}



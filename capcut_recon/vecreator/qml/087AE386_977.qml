import QtQuick

import FusionUI

import MaterialPanel



import VECreator

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBizUI



MaterialIconButton {

    property bool popup_visible: false

    property bool filter_no_condition: false

    width:32

    labelIconImg.height: 16

    labelIconImg.width: 8

    labelIconImg.sourceSize: Qt.size(8, 16)

    hoveredBgColor: LVColor.Transparency_White_012



    iconUrl: filter_no_condition ? "qrc:/MaterialPanel/resource/Base/filter_left.svg" : "qrc:/MaterialPanel/resource/Base/filter_color_left.svg"

    labelIconUrl: {

        if (filter_no_condition) {

            return popup_visible ? "qrc:/MaterialPanel/resource/Base/compose_right_up.svg" : "qrc:/MaterialPanel/resource/Base/compose_right_down.svg"

        }

        else {

            return popup_visible ? "qrc:/MaterialPanel/resource/Base/compose_color_up.svg" : "qrc:/MaterialPanel/resource/Base/compose_color_down.svg"

        }

    }

}

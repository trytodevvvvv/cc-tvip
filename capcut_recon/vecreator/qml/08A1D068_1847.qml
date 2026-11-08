Uimport QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import Player



import VECreator

LVMenu {

    id: root

    required property var generateViewModel

    readonly property int canvasRateItemHeight: 28

    property string curSelectItemId: "rate169"

    property bool isGenerateImage: true

    property var rateConfigs: [

        {

            "id": "rate169",

            "title": "16:9",

            "value": "16:9",

            "iconWidth": 16,

            "iconHeight": 9,

        },

        {

            "id": "rate32",

            "title": "3:2",

            "value": "3:2",

            "iconWidth": 16,

            "iconHeight": 11,

        },

        {

            "id": "rate43",

            "title": "4:3",

            "iconWidth": 16,

            "iconHeight": 12,

        },

        {

            "id": "ratesqure",

            "title": "1:1",

            "value": "1:1",

            "iconWidth": 16,

            "iconHeight": 16,

        },

        {

            "id": "rate34",

            "title": "3:4",

            "value": "3:4",

            "iconWidth": 12,

            "iconHeight": 16,

        },

        {

            "id": "rate23",

            "title": "2:3",

            "value": "2:3",

            "iconWidth": 11,

            "iconHeight": 16,

        },

        {

            "id": "rate916",

            "title": "9:16",

            "value": "9:16",

            "iconWidth": 9,

            "iconHeight": 16,

        }

    ]



    signal fromPopup()

    

    function clickItemCallback(configdata){

        if (configdata.id !== "ratecustom") {

            curSelectItemId = configdata.id;

        }



        generateViewModel.ratioValue = configdata.value

        // 

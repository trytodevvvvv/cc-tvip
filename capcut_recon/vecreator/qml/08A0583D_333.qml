Simport QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import Player



import VECreator

import GeneralBizUI

GuideDialog {

    id: root



    titleStr: i18n.tr("pc_preset_learning_tilte_1")

    

    Component.onCompleted: {

        listModel.append({text: "

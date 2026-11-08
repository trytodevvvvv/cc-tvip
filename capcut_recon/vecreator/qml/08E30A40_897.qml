import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import GeneralBizUI

import FusionUI

import FunctionPanel



import VECreator

import Purchase

import Algorithom

import account_service

import VipBiz



// Sound separation

PanelSettingsGroup {

    id: soundSeparationGroup

    title: i18n.tr("pc_sound_seperation_new")



    property SoundSeparationViewModel viewModel : null



    readonly property int item_margin: 16

    readonly property int submit_item_height: 24

    readonly property bool remainingSoundPutInVideo: viewModel?.remainingSoundPutInVideo ?? false



    dataHeight: separation_selector.height + item_margin + submit_item_height + standaloneUnderSummaryText.height + (standaloneUnderSummaryText.visible ? 44 : 32)



    width: parent.width

    useKeyFrame: false

    useReset: true

    vipFeature: true

    collapsed: true   // 

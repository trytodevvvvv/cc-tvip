Timport QtQuick

import FusionUI

import QtQml

import QtQuick

import QtQuick.Controls

import QtQuick.Window

import Qt5Compat.GraphicalEffects

import GeneralBiz

import HomeScene

import Purchase



import VECreator

import account_service

import PopupWndMgr

import SceneManager

LVWindow {

    id: root

    

    property MainTitleSubscribePopWinViewModel viewModel: null

    property var anchorsItem: null



    property bool isFirstFocusOut: true

    deleteOnClose: false

    showMaxBtn: false

    showMinBtn: false

    showCloseBtn: false

    resizable: false

    //darkMaskOpacity: 0.1

    movable: false

    color: LVColor.Clear

    windowBorder.width: 0

    flags: LVSystemInfo.isMac ? (Qt.FramelessWindowHint | Qt.Tool) : Qt.FramelessWindowHint



    width: 303

    height: 383



    signal sigExited()



    // 

import QtQuick

import QtQuick.Window

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import GeneralBiz

import FusionUI

import QtQuick.Layouts

import QtQml.Models

import VECreator

import PersonalPage

import FunctionPanel



import GeneralBizUI

LVPopupWindow {

    id: root

    visible: false

    onVisibleChanged: {

        // appContext.popupShow += (visible? 1 : -1)

        appContext.updatePopupList(this, visible);

    }

    // modality: Qt.NonModal

    // flags: vePlatform.isOSX() ? (Qt.Window |Qt.FramelessWindowHint): Qt.FramelessWindowHint

    // flags: vePlatform.isOSX() ? (Qt.Tool | Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus) : (Qt.Tool | Qt.FramelessWindowHint)



    // // 

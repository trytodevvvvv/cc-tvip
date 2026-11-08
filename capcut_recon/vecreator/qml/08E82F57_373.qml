import QtQuick

import QtQuick.Controls

import Qt5Compat.GraphicalEffects

import FusionUI

import GeneralBiz

import Agent



RadioButton {

    id: root

    

    readonly property alias titleText: text

    width: parent.width // As a general component, the width must be specified. The width may not be specified when using VERadioButton.

                        // 

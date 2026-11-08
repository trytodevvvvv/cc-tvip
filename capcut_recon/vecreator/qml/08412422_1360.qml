Oimport QtQuick

import QtQuick.Controls

import FusionUI

import VECreator

import GeneralBizUI

import GeneralBiz

import VipBiz



VEAnimBaseButton {

    id: root

    property string vipIdentifier: ""

    property bool isHide : false

    property alias vipLogoIconSizeType: vipLogo.iconSizeType

    property alias vipLogoIconEnabled: vipLogo.enabled



    function showButtonAnimate(isShow){

        if(isShow) {

            isHide = false;

            if(state !== ""){

                state = ""

            }

        } else {

            isHide = true;

            if(state === ""){

                state = "shrinkedState"

            }

        }

    }

    

    VipFeatureIcon {

        id: vipLogo

        vipIdentifier: root.vipIdentifier

        z: 1

        anchors {

            left: parent.right

            bottom: parent.top

            leftMargin:-12

            bottomMargin:-8

        }

    }

    

    states: State {

        name: "shrinkedState"

        PropertyChanges {

            target: root

            scale: 0

        }

    }



    transitions: Transition {

        PropertyAnimation {

            target: root

            property: "scale"

            duration: 500   // Duration is set to 1 second

            easing.type: Easing.InOutBack   // Set animation type

        }

    }

}



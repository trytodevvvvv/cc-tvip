import Qt.labs.lottieqt

import VECreator

import FusionUI



LottieAnimation {

    id: unLoginImage

    loops: LottieAnimation.Infinite

    quality: LottieAnimation.HighQuality

    source: LVColor.Color_Mode !==2 ? "qrc:/HomeScene/resources/cloud_not_login.json" : "qrc:/HomeScene/resources/cloud_not_login_light.json"

    autoPlay: true

    frameRate: 60

    onStateChanged: {

        if (status === LottieAnimation.Ready){

            gotoAndPlay(startFrame)

        }

    }

}



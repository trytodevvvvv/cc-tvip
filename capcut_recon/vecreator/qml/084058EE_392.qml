import QtQuick

import VECreator



Image {

    id: keyFrame



    property bool activedKeyFrame: false



    width: 18

    height: 18



    source: activedKeyFrame ?

                "qrc:/GeneralBizUI/resources/keyframe//segment_flag_active.svg" :

                "qrc:/GeneralBizUI/resources/keyframe//segment_flag_noactive.svg"



    sourceSize: Qt.size(width * 2, height * 2)

}



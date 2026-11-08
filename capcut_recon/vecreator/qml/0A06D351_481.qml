import QtQuick

import FusionUI

import VECreator



LVButton {

    id: root

    property bool isLoading: false



    disableMaskColor: LVColor.Alpha50B

    enabled: !isLoading

    iconUrl: isLoading ? "qrc:/MaterialPanel/resource/Base/loading.svg" : ""



    NumberAnimation {

        duration: 1000

        from: 0

        loops: Animation.Infinite

        property: "rotation"

        running: root.isLoading

        target: root.iconImg

        to: 360

    }

}



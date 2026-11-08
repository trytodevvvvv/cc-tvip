import FusionUI

import QtQuick



Item {

    id: root



    signal clicked()



    property bool loading: false



    width: 24

    height: 24



    onLoadingChanged: {

        if (!loading) {

            loadingIcon.rotation = 0

        }

    }



    QUIButton {

        anchors.fill: parent

        visible: !root.loading

        color: LVColor.Clear

        enabled: !root.loading

        mouseCursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

        toolTips: i18n.tr("pc_enhance_prompt_hovertip")

        iconWidth: 24

        iconHeight: 24

        iconSourceSize: Qt.size(48, 48)

        defaultIconSource: "qrc:/MaterialPanel/resource/ai_generate/ai_generate_prompt_enhance.svg"

        hoveredIconSource: "qrc:/MaterialPanel/resource/ai_generate/ai_generate_prompt_enhance_hover.svg"

        activedIconSource: hoveredIconSource



        onClicked: root.clicked()

    }

    Rectangle {

        anchors.fill:parent

        color: LVColor.Alpha6W_White_006

        visible:root.loading

        radius: 4

        Image {

            id: loadingIcon



            anchors.centerIn: parent

            visible: root.loading

            width: 20

            height: 20

            sourceSize: Qt.size(40, 40)

            source: "qrc:/MaterialPanel/resource/ai_generate/ai_generate_loading.svg"

        }

    }



    MouseArea {

        anchors.fill: parent

        enabled: root.loading

        cursorShape: Qt.ArrowCursor

    }



    NumberAnimation {

        target: loadingIcon

        property: "rotation"

        running: root.loading

        loops: Animation.Infinite

        from: 0

        to: 360

        duration: 1000

    }

}



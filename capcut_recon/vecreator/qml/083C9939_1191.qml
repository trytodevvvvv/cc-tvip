import QtQuick

import Qt5Compat.GraphicalEffects

import GeneralBizUI



ShapeRectangle {

    id: root



    property Item contentImage: null

    property bool finished: false



    Component.onCompleted: {

        if (contentImage !== null) {

            finished = true;

            contentImage.parent = root;

            contentImage.visible = contentImage.opacity === 0;

            contentImage.anchors.fill = root;

            contentImage.clip = true;

        }

    }

    onContentImageChanged: {

        if (!finished) {

            contentImage.parent = root;

            contentImage.visible = contentImage.opacity === 0;

            contentImage.anchors.fill = root;

            contentImage.clip = true;

        }

    }



    ShapeRectangle {

        id: mask

        anchors.fill: parent

        color: "red"

        leftTopRadius: parent.leftTopRadius

        leftBottomRadius: parent.leftBottomRadius

        rightTopRadius: parent.rightTopRadius

        rightBottomRadius: parent.rightBottomRadius

        visible: false

    }

    OpacityMask {

        anchors.fill: parent

        maskSource: mask

        source: contentImage

    }

}



import QtQuick

import QtQuick.Shapes

import VECreator



Shape {

    id: root

    property alias strokeColor: line.strokeColor

    property alias strokeWidth: line.strokeWidth

    property alias dashPattern: line.dashPattern

    ShapePath {

        id: line

        strokeColor: Qt.rgba(1, 0, 0, 1.0)

        strokeStyle: ShapePath.DashLine

        strokeWidth: 1

        fillColor: "transparent"

        dashPattern: [2, 2]

        startX: 0

        startY: 0

        PathLine { x: root.width; y: 0}

        PathLine { x: root.width; y: root.height}

        PathLine { x: 0; y: root.height}

        PathLine { x: 0; y: 0}

    }

}



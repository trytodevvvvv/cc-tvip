import QtQuick

import QtQuick.Shapes

import VECreator



Shape {

    id: root

    required property point begin

    required property point end

    property alias strokeColor: line.strokeColor

    property alias strokeWidth: line.strokeWidth

    property alias dashPattern: line.dashPattern

    ShapePath {

        id: line

        strokeColor: Qt.rgba(1, 0, 0, 1.0)

        strokeStyle: ShapePath.DashLine

        strokeWidth: 1

        dashPattern: [2, 2]

        startX: begin.x

        startY: begin.y

        PathLine { x: end.x; y: end.y}

    }

}



//Canvas {

//    id: root

//    required property point begin

//    required property point end

//    onPaint: {

//        var ctx = getContext("2d");

//        ctx.save()

//        ctx.clearRect(0, 0, canvasSize.width, canvasSize.height)

//        ctx.strokeStyle = Qt.rgba(1, 0, 0, 1.0)

//        ctx.lineWidth = 2

//        ctx.setLineDash([1])

//        ctx.beginPath()

//        ctx.moveTo(begin.x, begin.y)

//        ctx.lineTo(end.x, end.y)

//        ctx.stroke()

//        ctx.restore()

//    }

//    onBeginChanged: {

//        requestPaint()

//    }

//    onEndChanged: {

//        requestPaint()

//    }

//}



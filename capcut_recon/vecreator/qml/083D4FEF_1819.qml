import QtQml.Models

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import MaterialPanel

import FunctionPanel

import VECreator

import GeneralBizUI

import Material

import account_service

Canvas {

    id: root

    width: distance

    height: distance



    property real distance: 12 // Ring diameter

    property real progress: 0 // Progress , value 0 - 1

    property real borderWidth: 2 // Ring width

    property color circleColor: LVColor.Alpha90W_White_09

    property color backgroundColor: LVColor.Alpha30W_White_03

    property bool clockwise: true // Progress bar goes clockwise



    onProgressChanged: requestPaint();

    Component.onCompleted: requestPaint();



    onPaint: {

        var ctx = getContext("2d");

        ctx.clearRect(0, 0, root.width, root.height + 1);



        ctx.save()



        var radius = root.distance / 2

        // Background ring

        ctx.beginPath();

        ctx.arc(radius, radius, radius - root.borderWidth, 0, 2 * Math.PI);

        ctx.lineWidth = root.borderWidth;

        ctx.strokeStyle = root.backgroundColor

        ctx.stroke();



        // Progress ring

        ctx.beginPath();



        if(root.clockwise){// Clockwise

            var endAngle = -Math.PI / 2 + 2 * Math.PI * root.progress;

            ctx.arc(radius, radius, radius - root.borderWidth, -Math.PI / 2, endAngle);

        } else {    // Counterclockwise

            var endAngle = -Math.PI / 2 - 2 * Math.PI * root.progress;

            ctx.arc(radius, radius, radius - root.borderWidth, -Math.PI / 2, endAngle, true);

        }

        ctx.lineWidth = root.borderWidth;

        ctx.lineCap = "round";

        ctx.strokeStyle = root.circleColor;

        ctx.stroke();



        ctx.restore()

    }

}

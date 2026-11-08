import QtQml

import VECreator



QtObject {

    required property bool visible

    required property real x

    required property real y

    required property real width

    required property real height

    required property real rotation

    required property real radiusPercentage

    required property real margins

    function updateX(newX) {}

    function updateY(newY) {}

    function updateWidth(newWidth) {}

    function updateHeight(newHeight) {}

    function updateRotation(newRotation) {}

    function updateRadiusPer(newRadiusPer) {}

    function mapToRealXY(c) {

        return c-margins

    }

    function mapToRealSize(s) {

        return s+2*margins

    }

    function mapToTrackingRectXY(c) {

        return c+margins

    }

    function mapToTrackingRectSize(s) {

        return s-2*margins

    }

    function endRotationUpdate() {}

    function endRadiusUpdate() {}

}



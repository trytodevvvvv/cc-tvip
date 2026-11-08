import QtQuick

import GeneralBizUI

import FusionUI

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects



import GeneralBiz

Item {

	id: root



	property int radius: 6

	property string cssGradient: ""

	

	onCssGradientChanged: { updateGradient() }

	onWidthChanged: { updateGradient() }

	onHeightChanged: { updateGradient() }



	function convertAngleToPoints(angle) {

        // 

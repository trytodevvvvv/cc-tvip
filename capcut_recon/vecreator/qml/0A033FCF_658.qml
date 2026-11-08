import QtQuick

import GeneralBizUI

import FusionUI

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects



import GeneralBiz

import VipBiz

import VECreator



Item {

	id: root



	property int radius: 6

	property string bgColor: ""

	property var bgItem: null

	property var bgImageFillMode: Image.PreserveAspectCrop

	

	onBgColorChanged: { 

		console.log("bgColor changed: " + bgColor)

		if(bgItem !== null){

			bgItem.destroy()

			bgItem = null

		}



		let vimoValueType = AdQmlContext.adFunc.getVimoValueType(bgColor)



		if(vimoValueType == AdQmlContext.adFunc.vimoValueRgbaColor){	// 

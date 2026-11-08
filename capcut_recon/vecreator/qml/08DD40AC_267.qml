import QtQuick

import QtQuick.Controls

import FusionUI

import VECreator

import FunctionPanel



InspectorConatiner {

    id: root



    anchors.fill: parent

    property string nodeId: "FunctionPanel"

    viewModel: TemplateInspectorContainerViewModel{}

}



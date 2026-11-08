import QtQuick

import QtQuick.Controls

import QtQuick.Window

import GeneralBiz

import SceneManager

import VECreator



Item {

    id: root

    anchors.fill: parent

    property EditorLayoutContainerViewModel viewModel: EditorLayoutContainerViewModel {}

    property int mode:0

    property string nodeId: "EditPage"

    Component.onCompleted: {

        console.log("EditorLayoutContainer onCompleted==================:"+ viewModel.defaultMode)

        root.viewModel.setContainerItem(layoutContainer)

        root.viewModel.addEditorLayout(SceneMode.EM_Draft);

        root.viewModel.addEditorLayout(SceneMode.EM_CaptionTemplateCreator);

        root.viewModel.switchToEditorMode(viewModel.defaultMode); 

    }





    Connections {

        target: viewModel

        function onCurrentEditorModeChanged(newEditorMode,oldEditorMode) {

            console.log("EditorLayoutContainer viewModel onCurrentEditorModeChanged:",newEditorMode,oldEditorMode)

        }

    }





    function switchToEditorMode(editorMode,runAnimation) {

        root.viewModel.switchToEditorMode(editorMode,runAnimation)

    }



    Item {

        id: layoutContainer

        anchors.fill: parent

    }

}

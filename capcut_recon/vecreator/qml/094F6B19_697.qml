import QtQuick

import HomeScene

import FusionUI



QUIShapeRectangle {

  id: root



  anchors.fill: parent

  implicitWidth: 1280

  implicitHeight: 800



  property bool homePageActive: true



  Connections {

    target: HomePageViewModel



    function onBeforeEnterEditorOptimizeMemory() {

      root.homePageActive = false

    }

  }



  Connections {

    target: root.Window.window



    function onVisibleChanged() {

      if (root.Window.window) {

        root.homePageActive = root.Window.window.visible

      }

    }

  }



  Loader {

    anchors.fill: parent

    active: root.homePageActive && root.visible

    sourceComponent: HomePageAIAssetLibraryPage{}

  }

}



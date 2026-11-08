2import QtQuick

import FusionUI



Item {

  property var pageRoot



  width: 128

  height: 167



  Rectangle {

    width: 128

    height: 128

    radius: 6

    color: LVColor.Transparency_White_008

    border.width: 1

    border.color: LVColor.Transparency_White_008



    Image {

      anchors.centerIn: parent

      width: 32

      height: 32

      sourceSize: pageRoot.iconSourceSize(width, height)

      source: pageRoot.asset("icon_create_new.svg")

      fillMode: Image.PreserveAspectFit

    }



    MouseArea {

      anchors.fill: parent

      hoverEnabled: true

      cursorShape: Qt.PointingHandCursor

      onClicked: {

        if (pageRoot && pageRoot.openCreateDialog)

          pageRoot.openCreateDialog()

      }

    }

  }



  Text {

    x: 2

    y: 140

    width: 124

    text: i18n.tr("pc_library_assetCreation_nav_title")

    color: pageRoot.colorPrimary09OnDark

    font.pixelSize: pageRoot.lvFontSubtitleSemibold12

    font.weight: pageRoot.lvFontWeight500

    elide: Text.ElideRight

    maximumLineCount: 1

  }

}



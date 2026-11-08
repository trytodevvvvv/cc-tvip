timport QtQuick



Rectangle {

  property var pageRoot



  height: 44

  radius: 4

  color: pageRoot.colorPromoBackground

  visible: pageRoot.isLogin

           && !!pageRoot.activeBannerConfig

           && pageRoot.activeBannerConfig.visible === true

           && pageRoot.activeBannerConfig.text !== ""



  Row {

    anchors.left: parent.left

    anchors.leftMargin: 16

    anchors.right: parent.right

    anchors.rightMargin: 16

    anchors.verticalCenter: parent.verticalCenter

    spacing: 8



    Image {

      anchors.verticalCenter: parent.verticalCenter

      visible: pageRoot.activeBannerConfig.icon !== undefined && pageRoot.activeBannerConfig.icon !== ""

      width: 20

      height: 20

      sourceSize: pageRoot.iconSourceSize(width, height)

      source: pageRoot.bannerIconSource(pageRoot.activeBannerConfig.icon)

      fillMode: Image.PreserveAspectFit

    }



    Text {

      anchors.verticalCenter: parent.verticalCenter

      width: parent.width - (pageRoot.activeBannerConfig.icon !== undefined

                             && pageRoot.activeBannerConfig.icon !== "" ? 28 : 0)

      text: pageRoot.activeBannerConfig.text || ""

      color: pageRoot.colorPromoText

      font.pixelSize: pageRoot.lvFontSubtitleSemibold12

      font.weight: pageRoot.lvFontWeight500

      wrapMode: Text.NoWrap

      elide: Text.ElideRight

    }

  }

}



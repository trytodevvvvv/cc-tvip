import QtQuick



Item {

  property var pageRoot

  property var assetObject

  property bool isCreateEntry: false



  width: 128

  height: 167



  AiAssetLibraryCreateEntry {

    anchors.fill: parent

    visible: isCreateEntry

    pageRoot: parent.pageRoot

  }



  AiAssetLibraryCard {

    anchors.fill: parent

    visible: !isCreateEntry

    pageRoot: parent.pageRoot

    asset: parent.assetObject

  }

}



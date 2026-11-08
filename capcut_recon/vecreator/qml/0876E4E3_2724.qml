import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import account_service

import GeneralBizUI



Item {

    id: root

    anchors.fill: parent



    property TCLocalFlowerGridViewModel viewModel: TCLocalFlowerGridViewModel{

        Component.onCompleted: {

            if (root.viewModel != null) {

                gridview.baseViewModel = root.viewModel

                root.viewModel.collectionView = gridview.collectionView

            }

        }

    }



    onViewModelChanged: {

        if (root.viewModel != null) {

            gridview.viewModel = root.viewModel

            root.viewModel.collectionView = gridview.collectionView

            root.viewModel.viewDidLoad();

        }

    }



    onVisibleChanged: {

        viewModel.unSelectItems();

    }



    property bool dropAreaEnabled: true

    property real verticalMargin: 0

    property real horizontalMargin: 0



    Text {

        anchors {

            left: parent.left

            leftMargin: 14

            top: parent.top

            topMargin: 14

        }

        color: LVColor.Text_Primary

        font: LVFont.ButtonRegular11

        text: i18n.tr("my_characters")

    }



    VECollectionView {

        id: gridview

        baseViewModel: root.viewModel

        anchors.top: parent.top

        anchors.topMargin: 26

        anchors.left: parent.left

        anchors.leftMargin: 12

        anchors.right: parent.right

        anchors.bottom: parent.bottom

        anchors.bottomMargin: 15

        cacheBuffer: 10

        alwaysKeepItems: true

        color: LVColor.Black1_BG_Level3

        itemColSpacing: 16

        itemRowSpacing: 30

        itemWidth: 86

        itemHeight: 86

        visible: true

        interactive: false

        enableChangeInteractive: false

    }



    // 

    Item {

        id: emptyPanel

        anchors.fill: parent

        visible: viewModel.isEmpty



        Image {

            id: emptyImage

            anchors.centerIn: parent

            height: 82

            source: "qrc:/MaterialPanel/resource/Base/searchnodata_text.svg"

            sourceSize: Qt.size(width * 2, height * 2)

            width: 156

        }

        

        Text {

            color: LVColor.Grey1

            font: LVFont.ButtonRegular11

            text: i18n.tr("pc_stickers_no_data")

            wrapMode: Text.WordWrap

            width: 180

            horizontalAlignment: Qt.AlignHCenter



            anchors {

                horizontalCenter: parent.horizontalCenter

                top: emptyImage.bottom

                topMargin: 12

            }

        }

    }

}



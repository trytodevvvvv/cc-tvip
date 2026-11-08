import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import GeneralBiz

import FusionUI

import HomeScene



import VECreator

import WebReview

QUIShapeRectangle {

    id: root

    property BrandKitViewModel brandKitViewModel: null

    

    visible: false

    anchors {

        fill: parent

        topMargin: 46

    }

    

    Component {

        id: brandKitObjectComponent



        BrandKitViewModel {}

    }

    

    onVisibleChanged: {

        if (visible) {

            if (brandKitViewModel == null) {

                brandKitViewModel = brandKitObjectComponent.createObject(root)

                brandKitViewModel.setIsEnterprise(true)

            }

            

            root.brandKitViewModel.refreshEnterpriseId()

            

            if (cardView.brandKitViewModel != root.brandKitViewModel) {

                cardView.brandKitViewModel = root.brandKitViewModel

            }

        }

    }



    ColumnLayout {

        id: columnLayout

        anchors.fill: parent

        spacing: 0



        BrandKitTitleCom{

            id: title

            Layout.fillWidth: true

            Layout.preferredHeight: title.height

            Layout.leftMargin: 24

            Layout.rightMargin: 24

        }



        BrandKitCardCategoryView{

            id: cardView

            brandKitViewModel: root.brandKitViewModel

            

            bannerHeight: title.introduceVisible ? title.introduceHeight : 0

            Layout.fillWidth: true

            Layout.fillHeight: true

            Layout.topMargin: 24

            

            onSigCloseBanner: {

                title.isShowIntroduce(false)

            }

        }

    }

}



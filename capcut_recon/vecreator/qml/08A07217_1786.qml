import QtQuick

import Qt5Compat.GraphicalEffects

import GeneralBiz

import MaterialPanel



import VECreator

import GeneralBizUI



import FusionUI

OnlineResourceInfoView {

    id: root

    property OnlineMediaInfoViewModel viewModel : null

    baseViewModel: viewModel

    width: 120

    height: 80



    VELazyLoader {

        id: textLoader

        active: viewModel && MediaInfoViewModel.MediaInfoType_Video === viewModel.mediaType

        anchors {

            top: root.top

            topMargin: 4

            right: root.right

            rightMargin: 8

        }



        Text {

            id: durationLabel



            visible: viewModel && MediaInfoViewModel.MediaInfoType_Video === viewModel.mediaType

            text: viewModel !== null ? viewModel.duration : ""

            color: LVColor.White00

            font: LVFont.OverlineRegular10

            elide: Text.ElideMiddle



            anchors {

                top: textLoader.top

                right: textLoader.right

            }



            layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? visible : true



            layer.effect: DropShadow {

                transparentBorder: true

                horizontalOffset: 0

                verticalOffset: 0

                //samples: 5    //todo: qt620  ---  qt6 not support https://doc.qt.io/qt-6/qml-qt5compat-graphicaleffects-dropshadow.html,  qt5 with OpenGL shaders https://doc.qt.io/qt-5/qml-qtgraphicaleffects-dropshadow.html#samples-prop

                color: LVColor.Alpha50B_Black_05

            }

        }



        onLoaded: {

            textLoader.item.parentItem = root

        }

    }

    

    onViewModelChanged: {

        if (viewModel) viewModel.qmlInit()

    }

}



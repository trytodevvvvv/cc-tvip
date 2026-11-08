@import QtQuick



import VECreator

Rectangle {

    id: root



    width: 400

    height: 64

    anchors.centerIn: parent

    color: "transparent"



    Image {

        id: watermarkImage

        anchors.centerIn: parent

        anchors.fill: parent

        sourceSize: Qt.size(2 * width, 2 * height)

        asynchronous: true

        fillMode: Image.PreserveAspectFit

        layer.enabled: AppPerformanceGlobalConfig.layerVisibleOptimizeEnable ? visible : true



        visible: true

        source: "qrc:/Export/resources/big_brand_watermark.svg"

    }

}

Timport QtQuick

import FusionUI



Rectangle {

    id: root



    property var viewModel: null



    color: LVColor.Clear

    anchors.fill: parent



    Text {

        text: root.viewModel ? (root.viewModel.realTitle === "" ? root.viewModel.title : root.viewModel.realTitle) : ""

        anchors.left: parent.left

        anchors.top: parent.top

        anchors.topMargin: root.viewModel ? root.viewModel.titleTopMargin : 0

        color: LVColor.White0_Text_Primary

        font: LVFont.SubtitleMedium13

        visible: root.viewModel ? root.viewModel.titleVisible : false

    }

}

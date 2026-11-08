import QtQuick

import GeneralBiz

import FusionUI

import MaterialPanel

import GeneralBizUI



import VECreator



import FeedFlow

Item {

    id: root



    property NewSpaceTemplateItemViewModel viewModel: null

    readonly property real extraBorderAreaHeight: FeedFlowUtils.templateArchOptEnabled ? 28 : 0

    property TrackingReportHelper trackingReportHelper: TrackingReportHelper{}

    width: viewModel ? viewModel.width : 166

    height: viewModel ? viewModel.height : 104



    SubtitlesImportItem {

        anchors.fill: parent

        anchors.bottomMargin: -root.extraBorderAreaHeight

        importString: ""

        importBtnColor: LVColor.Black5

        underString: i18n.tr(viewModel?.isPersonalTemplate ? "pc_cloud_template_create_personal_button" : "pc_cloud_template_create_group_button_title")

        underTextFont: LVFont.SubtitleRegular12

        underTextColor: LVColor.Text_Primary

        underTextIconVisible: !(viewModel?.isPersonalTemplate) && (!(viewModel?.canPublishGroupTemplateNoLimit) || viewModel.freeGroupTemplateCount <= 0)

        underTextIconSource: "qrc:/HomeScene/resources/vipTeamIconNewSmall.svg"

        underSmallString: ""

        importRowTopMargin: (height - (underSmallString.length > 0 ? 66 : 50)) / 2 + 2

        underTextTopMargin: 12



        onImportBtnClicked: {

            viewModel?.importButtonClicked();

        }

    }

}



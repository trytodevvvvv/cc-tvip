import QtQuick

import QtQuick.Shapes

import GeneralBiz

import FusionUI

import MaterialPanel



import VECreator

import FunctionPanel

import QtQuick.Controls

import GeneralBizUI

import Qt5Compat.GraphicalEffects

import QtQuick.Layouts

import QtQuick.Window

import Cover



Item {

    id: root



    property AIMusicHistoryPageViewModel viewModel: null

    property int leftMargin: 12

    property int rightMargin: 12

    property string panelID: ""



    // Title and status

    Item {

        id: header

        anchors {

            left: parent.left

            right: parent.right

            top: parent.top

            topMargin: 16

            leftMargin: root.leftMargin

            rightMargin: root.rightMargin

        }

        height: 16



        Text {

            id: titleLabel

            text: i18n.tr("pc_aimusic_result_history")

            font: LVFont.ButtonSemibold11

            color: LVColor.Text_Primary

            anchors {

                left: parent.left

                top: parent.top

            }

            height: 16

            maximumLineCount: 1

        }

        // Task progress information

        Text {

            id: taskStatus

            text: root.viewModel.progressInfo

            font: LVFont.ButtonSemibold11

            color: LVColor.Grey1

            anchors {

                right: parent.right

                top: parent.top

            }

            height: 16

            maximumLineCount: 1

        }

    }



    // History list (including loading, error, empty status)

    CategoryInfoView {

        id: gridView

        panelID: root.panelID

        anchors {

            left: parent.left

            right: parent.right

            top: header.bottom

            bottom: parent.bottom

            topMargin: 8

        }

        itemWidth: width - root.rightMargin - root.leftMargin

        itemHeight: 48

        topMargin: 0

        leftMargin: root.leftMargin

        rightMargin: root.rightMargin

        contentTopMargin: 0

        contentBottomMargin: itemRowSpacing

        itemColSpacing: 0

        baseViewModel: root.viewModel

        autoLoadPanel: false

        footerHeight: 22

        footer: FeedFlowLoadMoreItem {

            id: loadMore

            viewModel: root.viewModel.loadMoreModel

            visible: loadMore.viewModel.loadStatus !== LoadMoreItemViewModel.Initial

        }

    }

}



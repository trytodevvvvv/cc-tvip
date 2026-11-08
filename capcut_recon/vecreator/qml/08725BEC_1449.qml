import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import TimeLine



import VECreator

import GeneralBizUI



LVMenu {

    id: root

    property bool prerenderEnable: false

    property bool segmentSelected: false

    property bool isSubDraft: false

    property PrerenderViewModel viewModel: PrerenderViewModel {}



    title: i18n.tr("render_pc")



    delegate: VEShortcutMenuItem {

        menuSpacing: root.menuSpacing

    }



    Action {

        id: allArea

        enabled: prerenderEnable

        text: i18n.tr("the_entire_timeline")

        onTriggered: {

            viewModel.prerenderAllArea()

        }

    }



    Action {

        id: selectArea

        enabled: prerenderEnable && !isSubDraft

        //shortcut: VEShortcut.prerenderSelectArea

        text: i18n.tr("access_point_area")

        onTriggered: {

            viewModel.prerenderSelectedRange()

        }

    }



    Action {

        id: segmentArea

        enabled: segmentSelected && prerenderEnable



        text: i18n.tr("region_the_fragmen_located")

        onTriggered: {

            viewModel.prerenderSelectedSegment()

        }

    }



    LVMenu.LVMenuSeparator {}



    Action {

        id: clearDraftPrerenderCache

        enabled: prerenderEnable



        text: i18n.tr("delete_draft_render_files")

        onTriggered: {

            viewModel.clearPrerenderCache()

        }

    }

}



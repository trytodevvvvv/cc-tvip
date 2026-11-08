import VECreator

import GeneralBiz

import FusionUI

import HomeScene

import account_service



HomePageCommonButton {

    property HomePageLocalDraftViewModel viewModel: null

    property TrackingReportHelper trackingReportHelper: TrackingReportHelper{}

    property string colorModeSvgProvider: "image://modecolor/"



    property string buttonStatus: {

        if (AccountQmlContext.isLogin && CloudAutoBackupManager.settings.uploadDrafts) {

            if (CloudAutoBackupManager.isSpaceNotEnough) {

                return "paused";

            } else {

                return "open";

            }

        } else {

            return "close";

        }

    }

    iconUrl: {

        let state = 'off';// on/off/err

        if (buttonStatus == "open") {

            state = "on";

        } else if (buttonStatus == "paused") {

            state = "err";

        } else if (buttonStatus == "close") {

            state = "off";

        }

        return colorModeSvgProvider + `qrc:/HomeScene/resources/auto_upload_${state}.svg`

    }

    text: i18n.tr("pc_sync_projects")

    textColor: {

        if (buttonStatus == "paused") {

            return LVColor.Track_VmRed

        } else {

            return LVColor.White0;

        }

    }

    onVisibleChanged: {

        if (visible) {

            trackingReportHelper.invokeReport(

                "cloud_home_auto_backup",

                JSON.stringify({

                    action_type: "enhance_show",

                    button_status: buttonStatus,

                }));

        }

    }

    onClicked: {

        trackingReportHelper.invokeReport(

            "cloud_home_auto_backup",

            JSON.stringify({

                action_type: "enhance_click",

                button_status: buttonStatus,

            }));

        let point = parent.mapToGlobal(x, y);

        viewModel.openAutoUploadWindow(Qt.rect(point.x, point.y, width, height))

    }

    onContainsMouseChanged: {

        if (containsMouse) {

            let point = parent.mapToGlobal(x, y);

            viewModel.openAutoUploadWindow(Qt.rect(point.x, point.y, width, height))

        }

    }

}



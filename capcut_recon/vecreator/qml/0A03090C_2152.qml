gimport QtQuick

import GeneralBiz

import GeneralBizUI

import FusionUI

import QtQuick.Controls

import QtQuick.Shapes

import Qt.labs.platform

import Qt5Compat.GraphicalEffects

import QtQuick.Layouts

import account_service

import Purchase



Item {

    id: root

    property var endTime: 0

    property string endTimeText: ""



    height: vipCountText.height



    function padZero(num) {

        return Math.max(0, Math.floor(Number(num) || 0)).toString().padStart(2, '0');

    }



    function countNow() {

        let timeDiff = endTime - Date.now()



        const days = Math.floor(timeDiff / (1000 * 60 * 60 * 24));

        const hours = Math.floor((timeDiff % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));

        const minutes = Math.floor((timeDiff % (1000 * 60 * 60)) / (1000 * 60));

        const seconds = Math.floor((timeDiff % (1000 * 60)) / 1000);



        let retText = "";

        if(days > 0) {

            retText += i18n.tr("pc_trash_delete_day").arg(days);

            retText += " ";

        }



        const paddedHours = padZero(hours);

        const paddedMinutes = padZero(minutes);

        const paddedSeconds = padZero(seconds);

        

        retText += i18n.tr("pc_hours_minutes_seconds_text").arg(paddedHours).arg(paddedMinutes).arg(paddedSeconds)



        return retText;

    }



    onEndTimeChanged: {

        if(root.endTime <= 0) {

            countTimer.stop()

        } else {

            root.endTimeText = countNow()

            countTimer.restart()

        }

    }



    Timer {

        id: countTimer

        property bool needRun: false

        interval: 1000

        repeat: true

        running: false

        onTriggered: {

            root.endTimeText = countNow()

        }

    }



    Text {

        id: vipCountText

        color: "#FFFFFF"

        font: LVFont.SubtitleRegular11

        text: root.endTimeText

        width: parent.width

        height: 20 * lineCount

        wrapMode: Text.WordWrap

        horizontalAlignment: Text.AlignHCenter

        verticalAlignment: Text.AlignVCenter

        textFormat: Text.RichText

    }

}

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

import MaterialPanel



QtObject {

    id: root



    property var connections : Connections {

        target: MaterialDeepLink

        function onSigJumpToUI(key) {

            root.onDeeplink(key);

        }

    }



    property var dumpLinkKeySearchReadyMap : new Map()

    property var dumpLinkKeyToTabKey : new Map()

    //

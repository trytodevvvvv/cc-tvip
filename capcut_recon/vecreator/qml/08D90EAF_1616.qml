Oimport QtQuick

import QtQuick.Controls

import VECreator



// @brief PanelSettingCommonViewContentColumn, fill container in horizontal direction, dynamically set height according to actual content in vertical direction

//

// @property containerWidth width of upper container

// @property containerHeight The height of the upper container

//

// @method positionViewAtItem The upper container scrolls to the position where the item is topped

Column {

    id: root



    property int containerWidth: 0

    property int containerHeight: 0



    property var embeddedControlBarView: null

    

    anchors {

        left: parent.left

        right: parent.right

    }

    

    onParentChanged: {

        root.containerWidth = Qt.binding(function(){

            return parent.containerWidth

        })

        root.containerHeight = Qt.binding(function(){

            return parent.containerHeight

        })



        // [cjh todo] I don't know why the set parent null appears once, causing the controlBar to fail. Try again here

        setControlBarEnabled(embeddedControlBarView ? true : false)

    }



    onVisibleChanged: {

        root.setControlBarEnabled(visible)

    }



    onEmbeddedControlBarViewChanged: {

        root.setControlBarEnabled(true)

    }

    

    function positionViewAtItem(item) {

        if (item && parent) {

            parent.positionViewAtItem(item)

        }

    }



    function setControlBarEnabled(enabled) {

        if (parent) {

            parent.setEmbeddedControlBarView(enabled ? embeddedControlBarView : null)

        }

    }

}



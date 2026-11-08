import QtQuick

import QtQuick.Controls

import GeneralBiz

import FusionUI

import VECreator

import GeneralBizUI





Item {

    id: root

    

    property SmartTextUnderlineControlViewModel viewModel: null

    property var underlineParent

    

    ListModel {

        id: underlineObjectModel

    }

    

    function createUnderline() {

        var component = Qt.createComponent("SmartTextUnderline.qml");

        var underlineListModel = viewModel.underlineListModel;

        var index = 0;

        console.log("count: " + underlineListModel.rowCount());

        while (index < underlineListModel.rowCount()) {

            var rect = underlineListModel.getUnderlineRect(index);

            

            var underline = component.createObject();

            console.log("Rect: " + rect);

            underline.underlineX = rect.x;

            underline.underlineY = vePlatform.isOSX() ? rect.y + rect.height - 0.8 : rect.y + rect.height;

            underline.underlineWidth = rect.width + 1;

            underline.underlineHeight = vePlatform.isOSX() ? 1 : 0.7;

            underline.visible = true;

            underline.parent = underlineParent;

            

            underlineObjectModel.append({"obj": underline});

            

            index++;

        }

        

        console.log("SmartTextUnderline Created!");

    }

    

    function clearUnderline() {

        while(underlineObjectModel.count > 0) {

            underlineObjectModel.get(0).obj.destroy();

            underlineObjectModel.remove(0);

        }

        console.log("All SmartTextUnderline Destroyed");

    }

    

    function resetUnderline() {

        console.log("Reset Underline!");

        clearUnderline();

        createUnderline();

    }

    

    Connections {

        target: viewModel

        function onUnderlineListModelChanged() {

            console.log("Underline ListModel Changed!");

            clearUnderline();

            createUnderline();

        }

    }

}



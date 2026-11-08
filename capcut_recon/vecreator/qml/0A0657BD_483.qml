import QtQuick

import GeneralBizUI



Loader {

    id: root

    property QtObject resourceItem: null

    active: source.length > 0

    source: resourceItem ? resourceItem.path : ""

    onResourceItemChanged: {

        if (resourceItem.path.length > 0) {

            rcc.registerLoader(root, resourceItem.resourceKey);

        } else {

            rcc.unRegisterLoader(root);

        }

    }

    Component.onDestruction: {

        rcc.unRegisterLoader(root);

    }

}



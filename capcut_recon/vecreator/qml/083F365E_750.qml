import QtQuick



QtObject {

    id: root



    readonly property int leftMargin: 87

    readonly property int rightMargin: 39

    readonly property int topMargin: 80

    readonly property int bottomMargin: 80



    function calculateSize(parent_item) {

        let max_width = parent_item.width - leftMargin - rightMargin

        let max_height = parent_item.height - topMargin - bottomMargin

        let ratio = 488.0 / 846.0 // height / width

        let final_height = max_width * ratio

        if (final_height > max_height) {

            final_height = max_height

        }

        let final_width = final_height / ratio



        return {

            width: final_width,

            height: final_height

        }

    }

}



 2023 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick 2.15

import VECreator

import GeneralBiz

import GeneralBizUI





// Commercial switches

VENewFilterBtn2 {

    id: businessSwitchBtn

    visible: canShow && !appContext.isEnterpriseEdition && CommercialMaterialUtil.enableFilterUncommericeMaterial



    model: [i18n.tr("pc_all"), i18n.tr("pc_commercial_icon_ok")]



    property QtObject viewModel: null

    property QtObject searchViewModel: null

    property QtObject currentViewModel: searchMode ? searchViewModel : viewModel

    property bool searchMode: false // Whether to search mode: true, start search; false, close search results

    property bool canShow: true

    property bool oldCollectionViewModel: false // Old architecture via setBussinessType



    Binding on selectedIndex {

        value: currentViewModel?.inBusinessType ?? 0

    }



    // Changes in business model, triggering interface

    function updateBusinessType(viewModel) {

        if (!viewModel) return



        // 0: All; 1: Commercially available

        console.log(" update Business Type, searchMode:", searchMode, viewModel?.inBusinessType, viewModel)

        if (viewModel?.inBusinessType !== undefined) {

            if (oldCollectionViewModel) {

                viewModel.setBusinessType(selectedIndex === 1, true)

            }

            else {

                viewModel.inBusinessType = selectedIndex === 1

            }

            console.log(" set Business Type:", viewModel.inBusinessType, ",selected index:", selectedIndex)

        }

    }



    // Option toggle

    onSelectedIndexChanged: {

        updateBusinessType(currentViewModel)

    }



    // Change the search mode, inBusinessType to make a pass

    function setSearchMode(new_search_mode) {

        console.log("setSearchMode", searchMode, new_search_mode)

        let currentViewModel = new_search_mode ? searchViewModel : viewModel

        updateBusinessType(currentViewModel)

        searchMode = new_search_mode

    }

}



 2023 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick 2.15

import VECreator

import GeneralBiz

import GeneralBizUI





// Commercial switches

VEFilterBtn {

    id: businessSwitchBtn

    visible: canShow && !appContext.isEnterpriseEdition && CommercialMaterialUtil.enableFilterUncommericeMaterial



    model: [i18n.tr("pc_all"), i18n.tr("pc_commercial_icon_ok")]



    property QtObject viewModel: null

    property QtObject searchViewModel: null

    property QtObject currentViewModel: searchMode ? searchViewModel : viewModel

    property bool searchMode: false // Whether to search mode: true, start search; false, close search results

    property bool canShow: true

    property bool newPaneControlViewModel: false



    Binding on selectedIndex {

        value: currentViewModel?.inBusinessType ?? 0

    }



    // Changes in business model, triggering interface

    function updateBusinessType(viewModel, need_track = true) {

        if (!viewModel) return



        // 0: All; 1: Commercially available

        console.log("old lzz update Business Type:",  viewModel?.inBusinessType, ",search mode:", searchMode, viewModel)

        if (viewModel?.inBusinessType !== undefined) {

            if (newPaneControlViewModel) {

                viewModel.inBusinessType = (selectedIndex === 1)

            }

            else {

                viewModel.setBusinessType(selectedIndex === 1, need_track)

            }

            console.log("old lzz set BusinessType",  viewModel.inBusinessType, ",selected index:",selectedIndex)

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

        updateBusinessType(currentViewModel, false)

        searchMode = new_search_mode

    }

}



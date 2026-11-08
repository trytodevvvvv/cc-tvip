 2023 Bytedance All rights reserved.

 **************************************************************************/

import QtQuick 2.15

import VECreator

import GeneralBiz

import GeneralBizUI





VECapsuleButtons {

    id: businessSwitchBtn

    visible: canShow && !appContext.isEnterpriseEdition && CommercialMaterialUtil.enableFilterUncommericeMaterial

    height: visible ? implicitedHeight : 0

    model: showMyFontsCategory

           ? [i18n.tr("pc_all"), i18n.tr("pc_commercial_icon_ok"), i18n.tr("pc_add_fonts_fontSelector_tabBar_tab_myFonts")]

           : [i18n.tr("pc_all"), i18n.tr("pc_commercial_icon_ok")]



    property QtObject viewModel: null

    property bool canShow: true

    property bool showMyFontsCategory: false



    Binding on selectedIndex {

        value: showMyFontsCategory && viewModel?.isMyFontsCategory

               ? 2

               : (viewModel?.inBusinessType ?? 0)

    }



    onSelectedIndexChanged: {

        var targetIndex = selectedIndex

        console.log("onSelectedIndexChanged"  ,  viewModel?.inBusinessType, viewModel)

        if (!viewModel) {

            return

        }

        if (viewModel.fontListOptimizationEnabled === true

                && typeof viewModel.selectFontCapsule === "function") {

            viewModel.selectFontCapsule(targetIndex)

            return

        }

        if (showMyFontsCategory && targetIndex === 2

                && typeof viewModel.selectMyFontsCategory === "function") {

            viewModel.setBusinessType(false)

            viewModel.selectMyFontsCategory()

            return

        }

        if (showMyFontsCategory && viewModel.isMyFontsCategory

                && typeof viewModel.selectFontCategory === "function") {

            viewModel.selectFontCategory(0)

        }

        if (viewModel.inBusinessType !== undefined) {

            viewModel.setBusinessType(targetIndex === 1)

            console.log("onSelectedIndexChanged"  , viewModel.inBusinessType, targetIndex)

        }

    }

}



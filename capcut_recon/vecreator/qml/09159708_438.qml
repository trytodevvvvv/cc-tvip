bimport QtQuick

import FusionUI

import GeneralBizUI

import Export



LVBanner {

    id: root

    property ShareToShortsBannerViewModel shareToShortsBannerViewModel: ShareToShortsBannerViewModel {}



    minMainTextPixelSize: 10

    maxMainTextPixelSize: 14

    allowSubTitleWrap: true

    lineCountLimit: 3

    minTopMargin: 0

    hideSubTitleWhenUngratified: true

    width: 240

    height: 72

    // NOTE(zhengdongxiong): 

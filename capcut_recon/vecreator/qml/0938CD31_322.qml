Aimport QtQml

import QtQuick

import VideoShare



BaseShareComponent {

    viewModel: TikTokStudioShareViewModel{}

    iconSource: "qrc:/VideoShare/resources/cc/export_tiktok_icon.svg"

    svgIcon: true

    titleText: viewModel.tiktokStudioTitle

    subtitleText: viewModel.tiktokStudioSubtitle

    height: 46

}



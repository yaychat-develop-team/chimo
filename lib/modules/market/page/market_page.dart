import 'dart:ui';

import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/commodity.pbenum.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_loading.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/market_logic.dart';
import 'market_sub_page.dart';

/// 市集首页。对齐 joyride `MarketPage`。
class MarketPage extends StatefulWidget {
  const MarketPage({super.key, this.defaultType});

  final CommodityType? defaultType;

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  late final MarketLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(MarketLogic(defaultType: widget.defaultType));
  }

  @override
  void dispose() {
    Get.delete<MarketLogic>(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.black,
      appBar: AppNavBar(
        trailing: GestureDetector(
          onTap: logic.openGoodsHistory,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: AppImage.avatar(SessionInfo.currentUser?.avatar, size: 32.w),
          ),
        ),
      ),
      backdrop: Chimo.image(
        AppAssets.marketTopBg,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
      ),
      body: Column(
        children: [
          Chimo.gap(height: 16.w),
          Obx(_saleInfo),
          _entrancesSection(),
          Expanded(child: Obx(_bodyTabView)),
        ],
      ),
    );
  }

  Widget _saleInfo() {
    final list = logic.saleInfos.toList();
    if (list.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 32.w,
      margin: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 7.w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.w),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: ColoredBox(
            color: Colors.white.withValues(alpha: 0.12),
            child: Swiper(
              axisDirection: AxisDirection.up,
              scrollDirection: Axis.vertical,
              autoplay: list.length > 1,
              autoplayDelay: 5000,
              itemCount: list.length,
              itemBuilder: (context, index) => _saleMarqueeItem(list[index]),
              onTap: (index) => logic.openBroadcast(list[index]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _saleMarqueeItem(BroadcastEvent item) {
    return Row(
      children: [
        AppImage.avatar(item.user.avatar, size: 26.w).marginOnly(left: 3.w, right: 8.w),
        Expanded(
          child: Text(
            item.content,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white70, fontSize: 13.sp, fontWeight: FontWeight.w600),
          ),
        ),
        Chimo.image(
          AppAssets.halfRightArrow,
          width: 12.w,
          fit: BoxFit.fitWidth,
          color: Colors.white54,
        ).marginSymmetric(horizontal: 18.w),
      ],
    );
  }

  Widget _entranceItem(String icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 164.w,
        height: 60.w,
        decoration: BoxDecoration(image: Chimo.decorationImage(icon, fit: BoxFit.scaleDown)!),
        padding: EdgeInsets.only(left: 20.w, right: 84.w, top: 12.w),
        child: Text(
          title,
          style: TextStyle(color: AppColors.white, fontSize: 14.sp, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _entrancesSection() {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 12.w, top: 8.w),
      child: Column(
        children: [
          Row(
            children: [
              _entranceItem(AppAssets.marketStellarIcon, 'Stellar', logic.openGacha),
              const Spacer(),
              _entranceItem(AppAssets.marketBountyIcon, 'Bounty', logic.openBounty),
            ],
          ),
          SizedBox(height: 10.w),
          Row(
            children: [
              _entranceItem(AppAssets.marketForgeIcon, 'Forge', logic.openForge),
              const Spacer(),
              _entranceItem(AppAssets.marketBoardIcon, 'Board', logic.openBoard),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bodyTabView() {
    if (logic.loading.value && logic.tabs.isEmpty) {
      return const AppLoading();
    }
    if (logic.tabs.isEmpty) {
      return const AppEmptyHolder.empty(
        message: 'No marketplace tabs',
        icon: AppAssets.friendsEmpty,
      );
    }
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF23212B), Color(0xFF101010)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.w)),
      ),
      child: Column(
        children: [
          SizedBox(height: 18.w),
          SizedBox(
            height: 24.w,
            child: TabBar(
              controller: logic.tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              padding: EdgeInsets.only(left: 10.w),
              labelPadding: const EdgeInsets.symmetric(horizontal: 10),
              dividerColor: Colors.transparent,
              labelColor: AppColors.white,
              unselectedLabelColor: Colors.white30,
              labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              unselectedLabelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
              tabs: [for (final t in logic.tabs) Tab(text: t.name)],
            ),
          ),
          SizedBox(height: 18.w),
          Expanded(
            child: TabBarView(
              controller: logic.tabController,
              children: [
                for (final t in logic.tabs)
                  MarketSubPage(key: ValueKey('market_${t.name}'), tab: t),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

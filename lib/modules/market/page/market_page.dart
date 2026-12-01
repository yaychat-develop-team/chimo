import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/constants/app_links.dart';
import '../../../common/models/server_client/commodity.pbenum.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/market_logic.dart';
import 'bounty_board_page.dart';
import 'goods_history_page.dart';
import 'market_board_page.dart';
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
  var _broadcastIndex = 0;
  Timer? _broadcastTimer;

  @override
  void initState() {
    super.initState();
    logic = Get.put(MarketLogic(defaultType: widget.defaultType));
    _broadcastTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final n = logic.saleInfos.length;
      if (!mounted || n <= 1) return;
      setState(() => _broadcastIndex = (_broadcastIndex + 1) % n);
    });
  }

  @override
  void dispose() {
    _broadcastTimer?.cancel();
    Get.delete<MarketLogic>(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: Colors.black,
      appBar: AppNavBar(
        trailing: GestureDetector(
          onTap: () => Get.to(() => const GoodsHistoryPage()),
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
          _entrances(),
          Expanded(child: Obx(_main)),
        ],
      ),
    );
  }

  Widget _saleInfo() {
    final list = logic.saleInfos;
    if (list.isEmpty) return const SizedBox.shrink();
    final item = list[_broadcastIndex % list.length];
    return Container(
      height: 32.w,
      margin: EdgeInsetsDirectional.only(start: 16.w, end: 16.w, bottom: 7.w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.w),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: ColoredBox(
            color: Colors.white.withValues(alpha: 0.12),
            child: GestureDetector(
              onTap: () {
                if (item.jumpUrl.isNotEmpty) AppJumper.handleScheme(item.jumpUrl);
              },
              child: Row(
                children: [
                  SizedBox(width: 3.w),
                  AppImage.avatar(item.user.avatar, size: 26.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      item.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 18.w),
                  Chimo.image(
                    AppAssets.halfRightArrow,
                    width: 12.w,
                    fit: BoxFit.fitWidth,
                    color: Colors.white54,
                  ),
                  SizedBox(width: 18.w),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _entrance(String icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 164.w,
        height: 60.w,
        decoration: BoxDecoration(image: DecorationImage(image: AssetImage(icon))),
        padding: EdgeInsetsDirectional.only(start: 20.w, end: 84.w, top: 12.w),
        child: Text(
          title,
          style: TextStyle(color: AppColors.white, fontSize: 14.sp, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _entrances() {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 16.w, end: 16.w, bottom: 12.w, top: 8.w),
      child: Column(
        children: [
          Row(
            children: [
              _entrance(AppAssets.marketStellarIcon, 'Stellar', () {
                AppJumper.toWeb(url: AppLinks.gashapon, title: 'Gacha');
              }),
              const Spacer(),
              _entrance(AppAssets.marketBountyIcon, 'Bounty', () {
                Get.to(() => const BountyBoardPage());
              }),
            ],
          ),
          SizedBox(height: 10.w),
          Row(
            children: [
              _entrance(AppAssets.marketForgeIcon, 'Forge', () {
                AppToast.info('Coming soon');
              }),
              const Spacer(),
              _entrance(AppAssets.marketBoardIcon, 'Board', () {
                Get.to(() => const MarketBoardPage());
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _main() {
    if (logic.loading.value && logic.tabs.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFFF41FF)));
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
              padding: EdgeInsetsDirectional.only(start: 10.w),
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

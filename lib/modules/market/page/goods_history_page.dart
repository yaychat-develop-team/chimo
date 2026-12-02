import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/constants/app_links.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../widgets/mine_goods_sheet.dart';
import 'goods_history_listing_page.dart';
import 'goods_history_record_page.dart';
import 'package:chimo/common/widgets/app_image.dart';

/// 交易记录 / 上架。对齐 joyride `GoodsHistoryPage`。
class GoodsHistoryPage extends StatefulWidget {
  const GoodsHistoryPage({super.key});

  @override
  State<GoodsHistoryPage> createState() => _GoodsHistoryPageState();
}

class _GoodsHistoryPageState extends State<GoodsHistoryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  ListingOverview? _overData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)..addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
    _loadOverview();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool get _enable =>
      _overData != null &&
      (!_overData!.listingLimit ||
          _overData!.listingNum < _overData!.availableListingNum);

  Future<void> _loadOverview() async {
    final rsp = await ChimoApis.merch.listings(1);
    if (rsp.ok && rsp.data != null) {
      _overData = rsp.data!.overview;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AppScaffold(
      backgroundColor: const Color(0xFF0A0A14),
      extendBody: true,
      backdrop: Chimo.image(AppAssets.marketGoodsBg, fit: BoxFit.fitWidth),
      appBar: const AppNavBar(
        title: 'My Trades',
        titleStyle: TextStyle(
          color: AppColors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Column(
            children: [
              SizedBox(
                height: MediaQuery.paddingOf(context).top + kToolbarHeight,
              ),
              _tabBar(),
              SizedBox(height: 14.w),
              if (_overData != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _overData!.listingLimit
                          ? 'Available listings : ${_overData?.listingNum} / ${_overData?.availableListingNum}'
                          : 'Available listings : Unlimited',
                      style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                    ),
                    GestureDetector(
                      onTap:
                          () => AppJumper.toWeb(
                            url: AppLinks.tradeRules,
                            title: 'Trade Rules',
                          ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: Icon(
                          Icons.help_outline,
                          color: Colors.white54,
                          size: 16.w,
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: 14.w),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    GoodsHistoryListingPage(),
                    GoodsHistoryRecordPage(),
                  ],
                ),
              ),
            ],
          ),
          if (_tabController.index == 0)
            Positioned(
              bottom: bottom,
              child: GestureDetector(
                onTap: () async {
                  if (_enable) {
                    await MineGoodsSheet.show(rate: _overData?.feeRate);
                    _loadOverview();
                  } else {
                    AppDialog.show(
                      title: 'Listing Limit Reached',
                      content:
                          'You have reached the maximum number of listings.',
                      buttons: DialogLoyoutStyle.confirmOnly,
                    );
                  }
                },
                child: Container(
                  width: 327.w,
                  height: 48.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AppImage.providerOf(AppAssets.marketBtn)!,
                      fit: BoxFit.fill,
                    ),
                  ),
                  child: Text(
                    'Sell',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tabBar() {
    return Container(
      height: 36.w,
      margin: EdgeInsets.symmetric(horizontal: 40.w),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(18.w),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(18.w),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF41FF), Color(0xFF6922FF)],
          ),
        ),
        labelColor: AppColors.white,
        unselectedLabelColor: AppColors.white,
        labelStyle: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500),
        unselectedLabelStyle: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
        ),
        tabs: const [Tab(text: 'Listings'), Tab(text: 'Records')],
      ),
    );
  }
}

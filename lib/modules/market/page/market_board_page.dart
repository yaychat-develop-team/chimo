import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/models/server_client/ranking_list.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/text_fmt.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_scaffold.dart';

/// 市集排行榜。对齐 joyride `MarketBoardPage`。
class MarketBoardPage extends StatefulWidget {
  const MarketBoardPage({super.key});

  @override
  State<MarketBoardPage> createState() => _MarketBoardPageState();
}

class _MarketBoardPageState extends State<MarketBoardPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  GetRankingListResp? _rankRsp;
  final _tradeInfos = <TradeInfo>[];

  List<RankingListItem> get _rankItems => _rankRsp?.items ?? const [];
  bool get _firstTab => _tabController.index == 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)..addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
    _loadRank();
    _loadTrade();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRank() async {
    final rsp = await ChimoApis.rankList.getRankList(RankingListType.TRADE);
    if (rsp.ok) {
      _rankRsp = rsp.data;
      if (mounted) setState(() {});
    }
  }

  Future<void> _loadTrade() async {
    final rsp = await ChimoApis.merch.hotTrade();
    if (rsp.ok && rsp.data != null) {
      _tradeInfos
        ..clear()
        ..addAll(rsp.data!.items);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor:
          _firstTab ? const Color(0xFF0B0130) : const Color(0xFF0A0A14),
      extendBody: true,
      backdrop: Chimo.image(
        _firstTab ? AppAssets.marketRankBg : AppAssets.marketGoodsBg,
        fit: BoxFit.fitWidth,
      ),
      appBar: const AppNavBar(
        title: 'Honor Rank',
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
              SizedBox(height: _firstTab ? 242.w : 16.w),
              Expanded(child: _firstTab ? _starsList() : _hotList()),
            ],
          ),
          if (_firstTab) ...[
            Positioned(bottom: 0, left: 0, right: 0, child: _bottomSelf()),
            Positioned(top: 120.w, child: _topThree(0)),
            Positioned(top: 179.w, left: 19.w, child: _topThree(1)),
            Positioned(top: 179.w, right: 19.w, child: _topThree(2)),
          ],
        ],
      ),
    );
  }

  Widget _tabBar() {
    return Container(
      height: 28.w,
      width: 200.w,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(14.w),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(14.w),
        ),
        labelColor: AppColors.white,
        unselectedLabelColor: Colors.white54,
        labelStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500),
        tabs: const [Tab(text: 'Stars'), Tab(text: 'Hot')],
      ),
    );
  }

  Widget _topThree(int index) {
    final first = index == 0;
    final item = index < _rankItems.length ? _rankItems[index] : null;
    const colors = [Color(0xFFFFFC60), Color(0xFFE3FDFF), Color(0xFFF7ECDB)];
    final frames = [
      AppAssets.marketFrame1,
      AppAssets.marketFrame2,
      AppAssets.marketFrame3,
    ];
    final bgs = [
      AppAssets.marketFrameBg1,
      AppAssets.marketFrameBg2,
      AppAssets.marketFrameBg3,
    ];
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: EdgeInsets.only(
            top: first ? 15.w : 3.w,
            left: first ? 10.w : 0,
            right: first ? 10.w : 0,
          ),
          child: AppImage.image(
            bgs[index],
            width: first ? 110.w : 102.w,
            height: first ? 197.w : 167.w,
            fit: BoxFit.cover,
          ),
        ),
        if (item != null)
          Positioned(
            top: first ? 31.w : 17.w,
            child: AppImage.avatar(item.avatar, size: first ? 68.w : 52.w),
          ),
        AppImage.image(
          frames[index],
          width: first ? 130.w : 86.w,
          height: first ? 130.w : 86.w,
          fit: BoxFit.cover,
        ),
        if (item != null)
          Positioned(
            top: first ? 121.w : 84.w,
            child: Column(
              children: [
                Text(
                  item.nickname,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.carLevel.name,
                  style: TextStyle(color: Colors.white70, fontSize: 10.sp),
                ),
                SizedBox(height: 4.w),
                Text(
                  'Volume',
                  style: TextStyle(color: colors[index], fontSize: 9.sp),
                ),
                Text(
                  TextFmt.compact(item.contribution.toInt()),
                  style: TextStyle(
                    color: colors[index],
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _starsList() {
    final count = max(0, _rankItems.length - 3);
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 100.w),
      itemCount: count,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(
            bottom: 8.w,
            left: 16.w,
            right: 16.w,
          ),
          width: 343.w,
          height: 72.w,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AppImage.providerOf(AppAssets.marketRankStartItemBg)!,
              fit: BoxFit.fitWidth,
            ),
          ),
          child: _rankRow('${index + 4}', _rankItems[index + 3]),
        );
      },
    );
  }

  Widget _rankRow(String rank, RankingListItem? item, {bool bottom = false}) {
    return Row(
      children: [
        SizedBox(
          width: bottom ? 45.w : 38.w,
          child: Text(
            rank,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: bottom ? AppColors.white : Colors.white54,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        AppImage.avatar(item?.avatar, size: 48.w),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item?.nickname ?? '',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item != null)
                Text(
                  item.carLevel.name,
                  style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                ),
            ],
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Volume',
              style: TextStyle(color: Colors.white54, fontSize: 9.sp),
            ),
            SizedBox(height: 2.w),
            Text(
              TextFmt.compact(item?.contribution.toInt() ?? 0),
              style: TextStyle(
                color: AppColors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(width: 16.w),
      ],
    );
  }

  Widget _hotList() {
    return ListView.builder(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      itemCount: _tradeInfos.length,
      itemBuilder: (context, index) {
        final info = _tradeInfos[index];
        return Container(
          margin: EdgeInsets.only(
            bottom: 10.w,
            left: 16.w,
            right: 16.w,
          ),
          padding: EdgeInsets.all(12.w),
          width: 343.w,
          height: 132.w,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AppImage.providerOf(AppAssets.marketRankHotItemBg)!,
              fit: BoxFit.fitWidth,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  AppImage.avatar(info.seller.avatar, size: 28.w),
                  SizedBox(width: 8.w),
                  Text(
                    info.seller.nickname,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    TimeFmt.recentAgo(info.tradeTime.toInt()),
                    style: TextStyle(color: Colors.white54, fontSize: 10.sp),
                  ),
                ],
              ),
              SizedBox(height: 10.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16.w),
                      bottomLeft: Radius.circular(16.w),
                      bottomRight: Radius.circular(16.w),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54.w,
                        height: 54.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.w),
                          color: const Color(0xFF10061A),
                        ),
                        alignment: Alignment.center,
                        child: AppImage.image(
                          info.itemInfo.url,
                          width: 48.w,
                          height: 48.w,
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 13.sp,
                            ),
                            children: [
                              TextSpan(text: 'Sold ${info.itemInfo.name} for '),
                              TextSpan(
                                text: '${info.price} Coins',
                                style: const TextStyle(
                                  color: Color(0xFFFDF652),
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bottomSelf() {
    if (_rankRsp == null) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7725D4), Color(0xFF220F44)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.w)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom,
        top: 8.w,
      ),
      child: _rankRow(
        _rankRsp!.isOnRank ? '${_rankRsp!.rank}' : '-',
        _rankRsp?.currentItem,
        bottom: true,
      ),
    );
  }
}

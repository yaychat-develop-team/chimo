import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../widgets/market_goods_tile.dart';

/// 购买记录。对齐 joyride `GoodsHistoryRecordPage`。
class GoodsHistoryRecordPage extends StatefulWidget {
  const GoodsHistoryRecordPage({super.key});

  @override
  State<GoodsHistoryRecordPage> createState() => _GoodsHistoryRecordPageState();
}

class _GoodsHistoryRecordPageState extends State<GoodsHistoryRecordPage>
    with AutomaticKeepAliveClientMixin {
  final _pager = PagerHelper<TradeInfo>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load(true);
  }

  Future<void> _load(bool init) => _pager.load(
    init,
    fetchData: (page) async {
      final rsp = await ChimoApis.merch.buyRecord(page);
      if (!rsp.ok || rsp.data == null) return null;
      return rsp.data!.items;
    },
    stateChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AppPullRefresh.list(
      onRefresh: () => _load(true),
      onLoadMore: () => _load(false),
      hasMore: _pager.hasMore,
      loadingMore: _pager.loadingMore,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      itemCount: _pager.datas.length,
      emptyBuilder: () {
        if (_pager.loading && _pager.datas.isEmpty) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (_pager.datas.isEmpty) {
          return AppEmptyHolder.error(
            message: 'No records',
            onRetry: () => _load(true),
            icon: AppAssets.friendsEmpty,
          );
        }
        return null;
      },
      itemBuilder: (context, index) => _card(_pager.datas[index]),
    );
  }

  Widget _card(TradeInfo item) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.w, left: 16.w, right: 16.w),
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        bottom: 20.w,
        top: 18.w,
      ),
      width: 343.w,
      height: 158.w,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AppImage.providerOf(AppAssets.marketGoodsItemBg)!,
          fit: BoxFit.fitWidth,
        ),
      ),
      child: Column(
        children: [
          MarketGoodsTile(
            itemInfo: item.itemInfo,
            footer: [
              SizedBox(height: 12.w),
              Row(
                children: [
                  Chimo.image(AppAssets.coin, width: 12, height: 12),
                  SizedBox(width: 3.w),
                  Text(
                    item.price.toString(),
                    style: TextStyle(
                      color: const Color(0xFFFDF652),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Text(
                'Seller',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11.sp,
                ),
              ),
              const Spacer(),
              AppImage.avatar(item.seller.avatar, size: 18.w),
              SizedBox(width: 4.w),
              Text(
                item.seller.nickname,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.w),
          Row(
            children: [
              Text(
                'Trade Time',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11.sp,
                ),
              ),
              const Spacer(),
              Text(
                TimeFmt.monthDayYearClock(
                  TimeFmt.toMilliseconds(item.tradeTime.toInt()),
                ),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

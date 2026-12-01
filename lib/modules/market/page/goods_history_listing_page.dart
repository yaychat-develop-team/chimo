import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';

/// 我的上架列表。对齐 joyride `GoodsHistoryListingPage`。
class GoodsHistoryListingPage extends StatefulWidget {
  const GoodsHistoryListingPage({super.key});

  @override
  State<GoodsHistoryListingPage> createState() => _GoodsHistoryListingPageState();
}

class _GoodsHistoryListingPageState extends State<GoodsHistoryListingPage>
    with AutomaticKeepAliveClientMixin {
  final _pager = PagerHelper<MerchItem>();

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
          final rsp = await ChimoApis.merch.listings(page);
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
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 40),
      itemCount: _pager.datas.length,
      emptyBuilder: () {
        if (_pager.loading && _pager.datas.isEmpty) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (_pager.datas.isEmpty) {
          return AppEmptyHolder.error(
            message: 'No listings',
            onRetry: () => _load(true),
            icon: AppAssets.friendsEmpty,
          );
        }
        return null;
      },
      itemBuilder: (context, index) => _card(_pager.datas[index]),
    );
  }

  Widget _card(MerchItem item) {
    final sold = item.status == MerchStatus.SOLD_OUT;
    final listing = item.status == MerchStatus.ON_SALE;
    return Container(
      margin: EdgeInsetsDirectional.only(bottom: 12.w, start: 16.w, end: 16.w),
      padding: EdgeInsetsDirectional.only(start: 20.w, end: 20.w, bottom: 16.w, top: 18.w),
      width: 343.w,
      height: 158.w,
      decoration: const BoxDecoration(
        image: DecorationImage(image: AssetImage(AppAssets.marketGoodsItemBg), fit: BoxFit.fitWidth),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 72.w,
                    height: 72.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10061A),
                      borderRadius: BorderRadius.circular(18.w),
                    ),
                    alignment: Alignment.center,
                    child: AppImage.image(item.itemInfo.url, width: 54.w, height: 54.w, fit: BoxFit.contain),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.itemInfo.name,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.w),
                        Row(
                          children: [
                            Text(
                              '${item.itemInfo.period} Days',
                              style: TextStyle(color: Colors.white54, fontSize: 10.sp),
                            ),
                            SizedBox(width: 3.w),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              decoration: const ShapeDecoration(
                                shape: StadiumBorder(),
                                color: Color(0x1AFDF652),
                              ),
                              child: Text(
                                '×${item.itemInfo.count}',
                                style: TextStyle(
                                  color: const Color(0xFFFDF652),
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.w),
                        Text(
                          'Posted: ${TimeFmt.monthDayYearClock(_toMs(item.postTime.toInt()))}',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10.sp),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chimo.image(AppAssets.coin, width: 12, height: 12),
                          SizedBox(width: 3.w),
                          Text(
                            item.price.toString(),
                            style: TextStyle(
                              color: const Color(0xFFFDF652),
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            '(Trading Fee: ${item.feeRate}%)',
                            style: TextStyle(color: Colors.white54, fontSize: 10.sp),
                          ),
                        ],
                      ),
                      Text(
                        'You receive after fee',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 9.sp),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (!sold)
                    GestureDetector(
                      onTap: listing
                          ? () async {
                              AppDialog.blockingProgress();
                              final rsp = await ChimoApis.merch.takeOffMerch(item.id.toString());
                              AppJumper.backIfPossible();
                              if (rsp.ok) {
                                AppToast.info('Taken off');
                                item.status = MerchStatus.OFF_SALE;
                                setState(() {});
                              } else {
                                AppToast.info(rsp.message.trim().isEmpty ? 'Failed' : rsp.message);
                              }
                            }
                          : null,
                      child: Container(
                        width: 78.w,
                        height: 32.w,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: listing ? const Color(0xFFFDF652) : const Color(0x1FFFFFFF),
                        ),
                        child: Text(
                          'Take Off',
                          style: TextStyle(
                            color: listing ? const Color(0xFF111111) : Colors.white54,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (sold)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: AppImage.image(AppAssets.marketGoodsSold, width: 70.w, height: 46.w),
            ),
        ],
      ),
    );
  }

  int _toMs(int ts) => ts < 100000000000 ? ts * 1000 : ts;
}

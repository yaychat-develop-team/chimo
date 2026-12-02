import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/commodity.pb.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../widgets/goods_detail_sheet.dart';

/// 市集 Tab 商品网格。对齐 joyride `MarketSubPage`。
class MarketSubPage extends StatefulWidget {
  const MarketSubPage({super.key, required this.tab});

  final CommodityTab tab;

  @override
  State<MarketSubPage> createState() => _MarketSubPageState();
}

class _MarketSubPageState extends State<MarketSubPage>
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
      final rsp = await ChimoApis.merch.getMerchList(
        widget.tab.type.name,
        page,
      );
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
    return AppPullRefresh.grid(
      onRefresh: () => _load(true),
      onLoadMore: () => _load(false),
      hasMore: _pager.hasMore,
      loadingMore: _pager.loadingMore,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: _pager.datas.length,
      empty:
          _pager.loading
              ? const Center(child: CupertinoActivityIndicator())
              : AppEmptyHolder.error(
                message: 'No items',
                onRetry: () => _load(true),
                icon: AppAssets.friendsEmpty,
              ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 13.w,
        mainAxisSpacing: 10.w,
        childAspectRatio: 106.w / 160.w,
      ),
      itemBuilder: (context, index) => _item(_pager.datas[index]),
    );
  }

  Widget _item(MerchItem item) {
    final isNew = item.flag == MerchFlag.NEW;
    final isHot = item.flag == MerchFlag.HOT;
    final isSold = item.status == MerchStatus.SOLD_OUT;
    final canBuy = !isSold;
    return GestureDetector(
      onTap: canBuy ? () => GoodsDetailSheet.show(item) : null,
      child: SizedBox(
        width: 106.w,
        height: 160.w,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              bottom: 0,
              child: Container(
                width: 106.w,
                height: 102.w,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AppImage.providerOf(AppAssets.marketItemBg)!,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 2.w,
              child: Opacity(
                opacity: isSold ? 0.3 : 1,
                child: AppImage.image(
                  item.itemInfo.url,
                  height: 66.w,
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
            if (isSold)
              Positioned(
                top: 19.w,
                child: AppImage.image(
                  AppAssets.marketSold,
                  width: 50.w,
                  height: 33.w,
                ),
              ),
            if (isNew || isHot)
              Positioned(
                right: 12.w,
                child: Container(
                  width: 28.w,
                  height: 14.w,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    gradient: LinearGradient(
                      colors:
                          isHot
                              ? const [Color(0xFFFFDF00), Color(0xFFFF3C00)]
                              : const [Color(0xFFFF794C), Color(0xFFFF1530)],
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    isHot ? 'HOT' : 'NEW',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 19.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6.w),
                    child: Text(
                      item.itemInfo.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.w),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.period > 0 ? '${item.period} Days' : 'Forever',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10.sp,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        decoration: const ShapeDecoration(
                          shape: StadiumBorder(),
                          color: Color(0x1AFDF652),
                        ),
                        child: Text(
                          '×${item.count}',
                          style: TextStyle(
                            color: const Color(0xFFFDF652),
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.w),
                  Opacity(
                    opacity: canBuy ? 1 : 0.3,
                    child: Container(
                      width: 68.w,
                      height: 22.w,
                      alignment: Alignment.center,
                      decoration: const ShapeDecoration(
                        shape: StadiumBorder(),
                        gradient: LinearGradient(
                          colors: [Color(0xFFFF41FF), Color(0xFF6922FF)],
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chimo.image(AppAssets.coin, width: 12, height: 12),
                          SizedBox(width: 3.w),
                          Text(
                            item.price.toString(),
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

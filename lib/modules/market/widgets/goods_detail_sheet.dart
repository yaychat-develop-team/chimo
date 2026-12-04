import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/commodity.pbenum.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';
import 'goods_buy_dialog.dart';
import 'share_friend_sheet.dart';
import 'market_sheet_frame.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 商品详情底部弹层。对齐 joyride `GoodsDetailPage`。
class GoodsDetailSheet extends StatelessWidget {
  const GoodsDetailSheet(this.item, {super.key});

  final MerchItem item;

  static Future<bool?> show(MerchItem item) {
    ChimoApis.merch.addGoodsHot(item.id.toInt());
    return AppBottomSheet.show<bool>(isScrollControlled: true, child: GoodsDetailSheet(item));
  }

  @override
  Widget build(BuildContext context) {
    final isResource = item.itemInfo.type == CommodityType.RESOURCE;
    final isMine = item.seller.id.toInt() == SessionInfo.uid;
    return Stack(
      children: [
        MarketSheetFrame(
          height: isResource ? 458 : 519,
          padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 40.w),
          child: Column(
            children: [
              AppImage.image(item.itemInfo.url, width: 120.w, height: 120.w),
              30.vGap,
              Align(
                alignment: Alignment.centerLeft,
                child: CMText.text(
                  item.itemInfo.name,
                ).setSpSize(18).setWeight(.w700).setMaxLines(1),
              ),
              5.vGap,
              Align(
                alignment: Alignment.centerLeft,
                child:
                    CmWidget(
                          child: CMText.text(
                            item.itemInfo.typeDesc.isNotEmpty
                                ? item.itemInfo.typeDesc
                                : item.itemInfo.type.name,
                          ).setSpSize(11).setColor(Colors.white54),
                        )
                        .setSize(height: 18.w)
                        .setPadding(EdgeInsets.symmetric(horizontal: 8.w))
                        .setBackground(Colors.white10)
                        .setRadius(4.w)
                        .setAlignment(Alignment.center),
              ),
              6.vGap,
              if (!isResource)
                _row(
                  'Level',
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < item.itemInfo.level.clamp(0, 5); i++)
                        Padding(
                          padding: EdgeInsets.only(left: i == 0 ? 0 : 2.w),
                          child: Chimo.image(AppAssets.dressStar, width: 12, height: 12),
                        ),
                      if (item.itemInfo.level <= 0) CMText.text('—').setSpSize(13),
                    ],
                  ),
                ),
              if (!isResource)
                _row(
                  'Duration',
                  CMText.text(item.period > 0 ? '${item.period} Days' : 'Forever').setSpSize(13),
                ),
              _row('Quantity', CMText.text('${item.count}').setSpSize(13)),
              _row(
                'Seller',
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppImage.avatar(item.seller.avatar, size: 24.w),
                    6.hGap,
                    CMText.text(item.seller.nickname).setSpSize(13),
                  ],
                ),
              ),
              _row(
                'Price',
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chimo.image(AppAssets.coin, width: 12, height: 12),
                    6.hGap,
                    CMText.text(
                      item.price.toString(),
                    ).setSpSize(13).setWeight(.w500).setColor(const Color(0xFFFDF652)),
                  ],
                ),
              ),
              15.vGap,
              Opacity(
                opacity: isMine ? 0.5 : 1,
                child: GestureDetector(
                  onTap: isMine ? null : () => _buy(context),
                  child: Container(
                    height: 48.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AppImage.providerOf(AppAssets.marketBtn)!,
                        fit: BoxFit.fill,
                      ),
                    ),
                    child: CMText.text('Buy').setSpSize(16).setWeight(.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 16.w,
          left: 0,
          right: 0,
          child: Row(
            children: [
              const Spacer(),
              CmWidget(
                child: Chimo.image(AppAssets.marketShare, width: 28, height: 28),
              ).setOnTap(() => ShareFriendSheet.show(item.id)),
              12.hGap,
              CmWidget(
                child: Chimo.image(AppAssets.marketClose, width: 28, height: 28),
              ).setOnTap(() => Get.back()),
              16.hGap,
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String title, Widget right) {
    return SizedBox(
      height: 38.w,
      child: Row(children: [CMText.text(title).setSpSize(13), const Spacer(), right]),
    );
  }

  Future<void> _buy(BuildContext context) async {
    if (item.price.toInt() > 1000) {
      final ok = await GoodsBuyDialog.show(item);
      if (ok != true) return;
    }
    AppDialog.blockingProgress();
    final cash = await ChimoApis.cash.balance();
    if (!cash.ok || cash.data == null) {
      AppJumper.backIfPossible();
      AppToast.info(cash.message.trim().isEmpty ? 'Failed' : cash.message);
      return;
    }
    if (cash.data!.coin < item.price.toInt()) {
      AppJumper.backIfPossible();
      await AppJumper.showRechargeSheet(price: item.price.toInt());
      return;
    }
    final rsp = await ChimoApis.merch.buyMerch(MerchBuyReq(id: item.id));
    AppJumper.backIfPossible();
    if (rsp.ok) {
      AppToast.info('Purchase successful');
      Get.back(result: true);
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Purchase failed' : rsp.message);
    }
  }
}

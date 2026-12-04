import 'dart:math';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';
import 'market_sheet_frame.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 上架设置。对齐 joyride `GoodsSettingPage`。
class GoodsSettingSheet extends StatefulWidget {
  const GoodsSettingSheet(this.item, {super.key, this.rate});

  final ItemInfo item;
  final int? rate;

  static Future<bool?> show(ItemInfo item, {int? rate}) {
    return AppBottomSheet.show<bool>(
      isScrollControlled: true,
      child: GoodsSettingSheet(item, rate: rate),
    );
  }

  @override
  State<GoodsSettingSheet> createState() => _GoodsSettingSheetState();
}

class _GoodsSettingSheetState extends State<GoodsSettingSheet> {
  final _countCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController();

  int get _maxCount => min(widget.item.count, 10);
  int get _maxPrice => 99999;

  @override
  void dispose() {
    _countCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          MarketSheetFrame(
            height: 570,
            padding: EdgeInsets.only(
              left: 24.w,
              right: 24.w,
              top: 40.w,
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              children: [
                AppImage.image(widget.item.url, width: 120.w, height: 120.w, fit: BoxFit.contain),
                16.vGap,
                CMText.text(widget.item.name).setSpSize(18).setWeight(.w700).setMaxLines(1),
                6.vGap,
                _periodCount,
                42.vGap,
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Quantity ',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: '(Max: $_maxCount)',
                          style: TextStyle(color: Colors.white54, fontSize: 13.sp),
                        ),
                      ],
                    ),
                  ),
                ),
                12.vGap,
                _stepper(_countCtrl, 1, _maxCount),
                24.vGap,
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Sale Price ',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: '(Maximum: $_maxPrice coins)',
                          style: TextStyle(color: Colors.white54, fontSize: 13.sp),
                        ),
                      ],
                    ),
                  ),
                ),
                12.vGap,
                CmWidget(
                      child: Row(
                        children: [
                          20.hGap,
                          Chimo.image(AppAssets.coin, width: 18, height: 18),
                          Expanded(
                            child: TextField(
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                              ),
                              keyboardType: TextInputType.number,
                              controller: _priceCtrl,
                              cursorColor: Colors.white,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.only(bottom: 8.w),
                                border: InputBorder.none,
                                hintText: 'Enter price',
                                hintStyle: TextStyle(color: Colors.white30, fontSize: 13.sp),
                              ),
                            ),
                          ),
                          38.hGap,
                        ],
                      ),
                    )
                    .setSize(height: 40.w)
                    .setBorder(Border.all(color: Colors.white24))
                    .setRadius(20.w),
                12.vGap,
                CMText.text(
                  'Tip: ${widget.rate ?? 0}% service fee will be charged for this transaction.',
                ).setSpSize(11).setColor(Colors.white54),
                24.vGap,
                GestureDetector(
                  onTap: _submit,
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
                    child: CMText.text('Sell').setSpSize(16).setWeight(.w700),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 16.w,
            right: 16.w,
            child: CmWidget(
              child: Chimo.image(AppAssets.marketClose, width: 28, height: 28),
            ).setOnTap(() => Get.back()),
          ),
        ],
      ),
    );
  }

  Widget get _periodCount => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (widget.item.period > 0)
        CMText.text('${widget.item.period} Days').setSpSize(10).setColor(Colors.white54),
      3.hGap,
      Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: const ShapeDecoration(shape: StadiumBorder(), color: Color(0x1AFDF652)),
        child: CMText.text(
          '×${widget.item.count}',
        ).setSpSize(9).setWeight(.w900).setColor(const Color(0xFFFDF652)),
      ),
    ],
  );

  Widget _stepper(TextEditingController ctrl, int min, int max) {
    return SizedBox(
      height: 40.w,
      child: Row(
        children: [
          CmWidget(
            child: AppImage.image(AppAssets.marketReduce, width: 40.w, height: 40.w),
          ).setOnTap(() {
            final v = int.tryParse(ctrl.text) ?? min;
            if (v > min) {
              ctrl.text = '${v - 1}';
            } else {
              AppToast.info('Minimum is $min');
            }
          }),
          6.hGap,
          Expanded(
            child: CmWidget(
              child: TextField(
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
                keyboardType: TextInputType.number,
                controller: ctrl,
                cursorColor: Colors.white,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.only(bottom: 2),
                  border: InputBorder.none,
                ),
              ),
            ).setBorder(Border.all(color: Colors.white24)).setRadius(20.w),
          ),
          6.hGap,
          CmWidget(
            child: AppImage.image(AppAssets.marketPlus, width: 40.w, height: 40.w),
          ).setOnTap(() {
            final v = int.tryParse(ctrl.text) ?? min;
            if (v < max) {
              ctrl.text = '${v + 1}';
            } else {
              AppToast.info('Maximum is $max');
            }
          }),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final price = int.tryParse(_priceCtrl.text) ?? 0;
    if (price == 0) {
      AppToast.info('Please enter a price');
      return;
    }
    final count = int.tryParse(_countCtrl.text) ?? 1;
    AppDialog.blockingProgress();
    final rsp = await ChimoApis.merch.saleMerch(
      SaleCommodityReq(
        id: widget.item.id,
        type: widget.item.type,
        validityPeriod: widget.item.period,
        price: Int64(price),
        count: count,
      ),
    );
    AppJumper.backIfPossible();
    if (rsp.ok) {
      AppToast.info('Listed successfully');
      Get.back(result: true);
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Failed' : rsp.message);
    }
  }
}

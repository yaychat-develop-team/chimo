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
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';
import 'market_sheet_frame.dart';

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
                AppImage.image(
                  widget.item.url,
                  width: 120.w,
                  height: 120.w,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 16.w),
                Text(
                  widget.item.name,
                  maxLines: 1,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.w),
                _periodCount,
                SizedBox(height: 42.w),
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
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.w),
                _stepper(_countCtrl, 1, _maxCount),
                SizedBox(height: 24.w),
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
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 13.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.w),
                Container(
                  height: 40.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.w),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 20.w),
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
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.only(bottom: 8.w),
                            border: InputBorder.none,
                            hintText: 'Enter price',
                            hintStyle: TextStyle(
                              color: Colors.white30,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 38.w),
                    ],
                  ),
                ),
                SizedBox(height: 12.w),
                Text(
                  'Tip: ${widget.rate ?? 0}% service fee will be charged for this transaction.',
                  style: TextStyle(color: Colors.white54, fontSize: 11.sp),
                ),
                SizedBox(height: 24.w),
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
              ],
            ),
          ),
          Positioned(
            top: 16.w,
            right: 16.w,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Chimo.image(AppAssets.marketClose, width: 28, height: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget get _periodCount => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (widget.item.period > 0)
        Text(
          '${widget.item.period} Days',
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
          '×${widget.item.count}',
          style: TextStyle(
            color: const Color(0xFFFDF652),
            fontSize: 9.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ],
  );

  Widget _stepper(TextEditingController ctrl, int min, int max) {
    return SizedBox(
      height: 40.w,
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              final v = int.tryParse(ctrl.text) ?? min;
              if (v > min) {
                ctrl.text = '${v - 1}';
              } else {
                AppToast.info('Minimum is $min');
              }
            },
            child: AppImage.image(
              AppAssets.marketReduce,
              width: 40.w,
              height: 40.w,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.w),
                border: Border.all(color: Colors.white24),
              ),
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
            ),
          ),
          SizedBox(width: 6.w),
          GestureDetector(
            onTap: () {
              final v = int.tryParse(ctrl.text) ?? min;
              if (v < max) {
                ctrl.text = '${v + 1}';
              } else {
                AppToast.info('Maximum is $max');
              }
            },
            child: AppImage.image(
              AppAssets.marketPlus,
              width: 40.w,
              height: 40.w,
            ),
          ),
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

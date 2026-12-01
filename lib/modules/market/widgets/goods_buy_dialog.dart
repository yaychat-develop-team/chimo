import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/text_fmt.dart';

/// 高价购买确认。对齐 joyride `GoodsBuyDialog`。
class GoodsBuyDialog extends StatelessWidget {
  const GoodsBuyDialog(this.item, {super.key});

  final MerchItem item;

  static Future<bool?> show(MerchItem item) {
    return Get.dialog<bool>(
      GoodsBuyDialog(item),
      barrierColor: Colors.black.withValues(alpha: 0.7),
    );
  }

  @override
  Widget build(BuildContext context) {
    final priceText = '${TextFmt.toCommaValue(item.price)} ${item.currency.name}';
    return Center(
      child: Container(
        width: 280.w,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.w), color: Colors.white),
        padding: EdgeInsetsDirectional.only(top: 24.w, bottom: 20.w, start: 16.w, end: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Confirm Purchase',
              style: TextStyle(color: const Color(0xFF333333), fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 10.w),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(color: const Color(0xFF666666), fontSize: 13.sp),
                  children: [
                    const TextSpan(text: 'You will spend '),
                    TextSpan(
                      text: '$priceText ',
                      style: TextStyle(
                        color: const Color(0xFF333333),
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(text: 'to buy '),
                    TextSpan(
                      text: item.itemInfo.name,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: [Color(0xFFFF41FF), Color(0xFF6922FF)],
                          ).createShader(const Rect.fromLTWH(0, 0, 200, 20)),
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20.w),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      height: 42.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECEDFF),
                        borderRadius: BorderRadius.circular(21.w),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: const Color(0xFF333333),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Get.back(result: true),
                    child: Container(
                      height: 42.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(21.w),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF41FF), Color(0xFF6922FF)],
                        ),
                      ),
                      child: Text(
                        'Confirm',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

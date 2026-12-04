import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/text_fmt.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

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
      child:
          CmWidget(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CMText.text(
                      'Confirm Purchase',
                    ).setSpSize(16).setWeight(.w700).setColor(const Color(0xFF333333)),
                    10.vGap,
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
                    20.vGap,
                    Row(
                      children: [
                        Expanded(
                          child:
                              CmWidget(
                                    child: CMText.text('Cancel')
                                        .setSpSize(16)
                                        .setWeight(.w600)
                                        .setColor(const Color(0xFF333333)),
                                  )
                                  .setSize(height: 42.w)
                                  .setAlignment(Alignment.center)
                                  .setBackground(const Color(0xFFECEDFF))
                                  .setRadius(21.w)
                                  .setOnTap(() => Get.back()),
                        ),
                        8.hGap,
                        Expanded(
                          child: CmButton(CMText.text('Confirm').setSpSize(16).setWeight(.w600))
                              .setSize(height: 42)
                              .setRadius(21.w)
                              .setGradient(
                                const LinearGradient(
                                  colors: [Color(0xFFFF41FF), Color(0xFF6922FF)],
                                ),
                              )
                              .setOnTap(() => Get.back(result: true)),
                        ),
                      ],
                    ),
                  ],
                ),
              )
              .setSize(width: 280.w)
              .setPadding(EdgeInsets.only(top: 24.w, bottom: 20.w, left: 16.w, right: 16.w))
              .setBackground(Colors.white)
              .setRadius(16.w),
    );
  }
}

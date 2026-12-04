import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../app/chimo_api.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/couple.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/app_toast.dart';
import '../../../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 送礼解锁 21 日挑战弹窗。对齐 joyride `SendGiftDialog`。
///
/// 返回 `true` 表示专属礼物已送出成功。
abstract final class RomanceSendGiftDialog {
  static Future<bool?> show(CoupleInfo coupleInfo) {
    return Get.dialog<bool>(
      RomanceSendGiftDialogBody(coupleInfo: coupleInfo),
      barrierColor: AppColors.black60,
    );
  }
}

class RomanceSendGiftDialogBody extends StatefulWidget {
  const RomanceSendGiftDialogBody({super.key, required this.coupleInfo});

  final CoupleInfo coupleInfo;

  @override
  State<RomanceSendGiftDialogBody> createState() => _RomanceSendGiftDialogBodyState();
}

class _RomanceSendGiftDialogBodyState extends State<RomanceSendGiftDialogBody> {
  var _sending = false;

  Future<void> _unlock() async {
    if (_sending) return;
    final info = widget.coupleInfo;
    final itemId = info.itemId.toString();
    final uid2 = info.uid2.toString();
    if (itemId.isEmpty || itemId == '0' || uid2.isEmpty || uid2 == '0') {
      AppToast.info('Gift unavailable');
      return;
    }
    setState(() => _sending = true);
    final res = await ChimoApis.cash.sendGift(receiverIds: [uid2], itemId: itemId, count: 1);
    if (!mounted) return;
    setState(() => _sending = false);
    if (res.ok) {
      Get.back(result: true);
    } else {
      AppToast.info(res.message.isEmpty ? 'Send failed' : res.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.coupleInfo;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                82.vGap,
                Container(
                  width: 300.w,
                  height: 350.w,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AppImage.providerOf(AppAssets.romanceAlertBg)!,
                      fit: BoxFit.fill,
                    ),
                  ),
                  child: Column(
                    children: [
                      58.vGap,
                      CMText.text(
                        'Your Story Begins',
                      ).setSpSize(16).setWeight(.w700).setColor(const Color(0xFFFF007E)),
                      14.vGap,
                      Container(
                        width: 268.w,
                        height: 88.w,
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AppImage.providerOf(AppAssets.romanceRelationBg)!,
                            fit: BoxFit.fill,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.white),
                              ),
                              child: AppImage.avatar(info.avatar1, size: 48.w),
                            ),
                            const Spacer(),
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.white),
                              ),
                              child: AppImage.avatar(info.avatar2, size: 48.w),
                            ),
                          ],
                        ),
                      ),
                      14.vGap,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child:
                            CMText.text(
                                  'Exchange ${info.itemName} to unlock the “21-Day Love Challenge” and earn sweet rewards together!',
                                )
                                .setSpSize(14)
                                .setColor(const Color(0xFFFF007E))
                                .setHeight(1.35)
                                .setTextAlign(.center),
                      ),
                      const Spacer(),
                      CmWidget(
                            child: _sending
                                ? SizedBox(
                                    width: 22.w,
                                    height: 22.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : CMText.text('Unlock by Gifting').setSpSize(16).setWeight(.w700),
                          )
                          .setSize(width: 240.w, height: 48.w)
                          .setAlignment(Alignment.center)
                          .setBackground(const Color(0xFFFF007E))
                          .setRadius(24.w)
                          .setOnTap(_sending ? null : _unlock),
                      22.vGap,
                    ],
                  ),
                ),
                24.vGap,
                CmWidget(
                  child: Icon(Icons.cancel, color: AppColors.white70, size: 28.w),
                ).setOnTap(() => Get.back()),
              ],
            ),
            AppImage.image(AppAssets.romanceTitleBg, width: 257.w, fit: BoxFit.fitWidth),
          ],
        ),
      ),
    );
  }
}

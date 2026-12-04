import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/auction.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 拍卖成交 / 流拍弹窗。对齐 joyride Success/Fail Dialog + 流程图匹配/流拍动效。
abstract final class AuctionResultDialogs {
  static Future<void> showSuccess(AuctionResult result) {
    return Get.dialog<void>(
      _AuctionSuccessDialog(result: result),
      barrierColor: Colors.black.withValues(alpha: 0.55),
      barrierDismissible: false,
    );
  }

  static Future<void> showFail() {
    return Get.dialog<void>(
      const _AuctionFailDialog(),
      barrierColor: Colors.black.withValues(alpha: 0.55),
      barrierDismissible: true,
    );
  }
}

class _AuctionSuccessDialog extends StatefulWidget {
  const _AuctionSuccessDialog({required this.result});

  final AuctionResult result;

  @override
  State<_AuctionSuccessDialog> createState() => _AuctionSuccessDialogState();
}

class _AuctionSuccessDialogState extends State<_AuctionSuccessDialog> {
  Timer? _timer;
  late int _remain;

  @override
  void initState() {
    super.initState();
    final expire = widget.result.expire.toInt();
    _remain = expire > 0 ? expire : 10;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remain--);
      if (_remain <= 0) {
        _timer?.cancel();
        Get.back<void>();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close() {
    _timer?.cancel();
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final artist = widget.result.artist.nickname.trim();
    final agent = widget.result.agent.nickname.trim();
    final artistName = artist.isEmpty ? 'Artist' : artist;
    final agentName = agent.isEmpty ? 'Agent' : agent;
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            // 全宽背景
            SizedBox(
              width: 1.sw,
              height: 613.w,
              child: Chimo.image(
                AppAssets.auctionSuccessBg,
                width: 1.sw,
                height: 613.w,
                fit: BoxFit.fill,
              ),
            ),
            Positioned(
              top: 189.w,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 280.w,
                    padding: EdgeInsets.fromLTRB(24.w, 67.w, 24.w, 15.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(36.w),
                      image: DecorationImage(
                        image: AppImage.providerOf(AppAssets.auctionSuccessBgSmall)!,
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: TextStyle(
                              color: AppColors.black1C1C1E,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                            children: [
                              TextSpan(
                                text: agentName,
                                style: const TextStyle(
                                  color: Color(0xFFBF3AFC),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const TextSpan(text: ' signed '),
                              TextSpan(
                                text: artistName,
                                style: const TextStyle(
                                  color: Color(0xFFBF3AFC),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        16.vGap,
                        CMText.text('$artistName is now worth ${widget.result.currentValue} coins!')
                            .setSpSize(12)
                            .setColor(AppColors.black2A2A2A.withValues(alpha: 0.65))
                            .setTextAlign(.center),
                        10.vGap,
                        SizedBox(
                          width: 232.w,
                          height: 90.w,
                          child: Stack(
                            children: [
                              Chimo.image(
                                AppAssets.auctionSuccessArrowBg,
                                width: 232.w,
                                height: 90.w,
                                fit: BoxFit.fill,
                              ),
                              Positioned(
                                left: 0,
                                bottom: 20.w,
                                child: SizedBox(
                                  width: 98.w,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Chimo.image(
                                            AppAssets.auctionCoin,
                                            width: 16.w,
                                            height: 16.w,
                                          ),
                                          2.hGap,
                                          CMText.text('${widget.result.originalValue}')
                                              .setSpSize(18)
                                              .setWeight(FontWeight.w600)
                                              .setForeground(
                                                Paint()
                                                  ..shader = const LinearGradient(
                                                    colors: [Color(0xFFFC5CC6), Color(0xFFFC475F)],
                                                  ).createShader(const Rect.fromLTWH(0, 0, 80, 24)),
                                              ),
                                        ],
                                      ),
                                      CMText.text('Opening')
                                          .setSpSize(10)
                                          .setColor(AppColors.black2A2A2A.withValues(alpha: 0.45)),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 24.w,
                                child: SizedBox(
                                  width: 120.w,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Chimo.image(
                                            AppAssets.auctionCoin,
                                            width: 16.w,
                                            height: 16.w,
                                          ),
                                          2.hGap,
                                          CMText.text('${widget.result.currentValue}')
                                              .setSpSize(24)
                                              .setWeight(.w800)
                                              .setColor(AppColors.black1C1C1E),
                                        ],
                                      ),
                                      CMText.text('Final')
                                          .setSpSize(10)
                                          .setColor(AppColors.black2A2A2A.withValues(alpha: 0.45)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        14.vGap,
                        CMText.text('Auto close in ${_remain}s')
                            .setSpSize(10)
                            .setColor(AppColors.black2A2A2A.withValues(alpha: 0.4))
                            .setTextAlign(.center),
                      ],
                    ),
                  ),
                  16.vGap,
                  CmWidget(
                    child: Chimo.image(AppAssets.auctionCircleClose, width: 28.w, height: 28.w),
                  ).setOnTap(_close),
                ],
              ),
            ),
            Positioned(top: 145.w, left: 106.w, child: _avatar(widget.result.agent.avatar)),
            Positioned(top: 145.w, right: 106.w, child: _avatar(widget.result.artist.avatar)),
            Positioned(
              top: 171.w,
              child: Chimo.image(AppAssets.auctionSuccessHeart, width: 36.w, height: 36.w),
            ),
            Positioned(
              top: 236.w,
              child: Chimo.image(AppAssets.auctionSuccessShadow, width: 112.w, height: 7.w),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String url) {
    return Container(
      width: 88.w,
      height: 88.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: 2.w),
      ),
      child: ClipOval(child: AppImage.avatar(url, size: 84.w)),
    );
  }
}

class _AuctionFailDialog extends StatelessWidget {
  const _AuctionFailDialog();

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                35.vGap,
                Container(
                  width: 280.w,
                  padding: EdgeInsets.fromLTRB(20.w, 70.w, 20.w, 43.w),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(36.w),
                    image: DecorationImage(
                      image: AppImage.providerOf(AppAssets.auctionSuccessBgSmall)!,
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CMText.text('Auction Failed')
                          .setSpSize(16)
                          .setWeight(.w600)
                          .setColor(AppColors.black1C1C1E)
                          .setTextAlign(.center),
                      6.vGap,
                      CMText.text('No winning bid this round. Back to preparation.')
                          .setSpSize(13)
                          .setColor(AppColors.black2A2A2A.withValues(alpha: 0.65))
                          .setHeight(1.35)
                          .setTextAlign(.center),
                    ],
                  ),
                ),
                20.vGap,
                CmWidget(
                  child: Chimo.image(AppAssets.auctionCircleClose, width: 28.w, height: 28.w),
                ).setOnTap(() => Get.back<void>()),
              ],
            ),
            Chimo.image(AppAssets.auctionBidFailBg, width: 118.w, height: 92.w),
          ],
        ),
      ),
    );
  }
}

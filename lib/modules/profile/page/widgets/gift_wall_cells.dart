import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/models/server_client/gift_wall.pb.dart';
import '../../../../common/models/server_client/user.pb.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_button.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../app/storage/app_storage.dart';
import '../../../../common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

enum GiftWallCellMode { wall, showcase, vault }

/// 礼物墙格子。对齐 oumi `GiftWallItemPage`。
class GiftWallGiftCell extends StatelessWidget {
  const GiftWallGiftCell({
    super.key,
    required this.item,
    required this.mode,
    required this.mine,
    this.onSend,
    this.onToggle,
  });

  final GiftItem item;
  final GiftWallCellMode mode;
  final bool mine;
  final VoidCallback? onSend;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final lighten = item.isHighlight;
    final showGray = mode == GiftWallCellMode.wall && !lighten;
    final level = item.level.clamp(1, 3);
    final bg = showGray ? AppAssets.giftWallItemBgGray : AppAssets.giftWallItemBg(level);
    final now = DateTime.now().millisecondsSinceEpoch;
    final limitSend =
        item.isTimeLimited &&
        (now > item.limitTimeEnd.toInt() || now < item.limitTimeStart.toInt());
    final compactTop = mode != GiftWallCellMode.wall || (mine && showGray);
    final topMargin = compactTop ? 28.w : 23.w;
    final nameTop = compactTop ? 109.w : 95.w;

    return SizedBox(
      width: 112.w,
      height: 162.w,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Chimo.image(bg, width: 112.w, height: 162.w, fit: BoxFit.fill),
          Positioned(
            top: topMargin,
            child: showGray
                ? ColorFiltered(
                    colorFilter: const ColorFilter.matrix(<double>[
                      0.2126,
                      0.7152,
                      0.0722,
                      0,
                      0,
                      0.2126,
                      0.7152,
                      0.0722,
                      0,
                      0,
                      0.2126,
                      0.7152,
                      0.0722,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: Chimo.image(item.icon, width: 64.w, height: 64.w, fit: BoxFit.contain),
                  )
                : Chimo.image(item.icon, width: 64.w, height: 64.w, fit: BoxFit.contain),
          ),
          if (!showGray && item.senderHeadImg.trim().isNotEmpty)
            Positioned(
              top: topMargin + 46.w,
              right: 20.w,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 0.5.w),
                ),
                child: Chimo.image(
                  item.senderHeadImg,
                  width: 18.w,
                  height: 18.w,
                  circle: true,
                  fallbackAsset: AppAssets.avatarPlace,
                ),
              ),
            ),
          Positioned(
            top: nameTop,
            left: 4.w,
            right: 4.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CMText.text(item.name)
                    .setSpSize(9)
                    .setWeight(.w400)
                    .setMaxLines(1)
                    .setTextAlign(.center)
                    .setOverflow(.ellipsis),
                if (lighten && mode == GiftWallCellMode.wall)
                  Padding(
                    padding: EdgeInsets.only(top: 1.w, bottom: 2.w),
                    child: CMText.text(
                      '×${item.receiveCount}',
                    ).setSpSize(10).setColor(AppColors.white50),
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Chimo.image(AppAssets.coin, width: 10.w, height: 10.w),
                    3.hGap,
                    CMText.text('${item.price}').setSpSize(10).setColor(AppColors.yellowFFC83D),
                  ],
                ),
                if (!mine &&
                    !lighten &&
                    mode == GiftWallCellMode.wall &&
                    !limitSend &&
                    onSend != null)
                  Padding(
                    padding: EdgeInsets.only(top: 2.w),
                    child: CmWidget(child: CMText.text('Send Gift').setSpSize(9).setWeight(.w500))
                        .setSize(width: 78.w, height: 16.w)
                        .setAlignment(Alignment.center)
                        .setRadius(9.w)
                        .setBorder(Border.all(color: AppColors.white, width: 0.6.w))
                        .setOnTap(onSend),
                  ),
              ],
            ),
          ),
          if (mode == GiftWallCellMode.wall && item.isTimeLimited)
            Positioned(
              top: 22.w,
              right: 0,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3.w),
                  gradient: const LinearGradient(colors: [Color(0xFFFF8E15), Color(0xFFFF201D)]),
                ),
                child: CMText.text('Limited').setSpSize(9).setWeight(.w500),
              ),
            ),
          if (mode != GiftWallCellMode.wall && onToggle != null)
            Positioned(
              top: 7.w,
              right: 0,
              child: CmWidget(
                child: Chimo.image(
                  mode == GiftWallCellMode.showcase
                      ? AppAssets.giftWallReduce
                      : AppAssets.giftWallAdd,
                  width: 20.w,
                  height: 20.w,
                ),
              ).setOnTap(onToggle),
            ),
        ],
      ),
    );
  }
}

/// 卡片格子。对齐 oumi `GiftWallCardPage`。
class GiftWallCardCell extends StatelessWidget {
  const GiftWallCardCell({super.key, required this.item, required this.onTap});

  final CardInfo item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlock = item.canActive;
    final level = item.level.clamp(1, 3);
    return CmWidget(
      child: SizedBox(
        width: 166.w,
        height: 312.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CmWidget(
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Opacity(
                        opacity: unlock ? 1 : 0.3,
                        child: Chimo.image(
                          item.icon,
                          width: 158.w,
                          height: 220.w,
                          fit: BoxFit.cover,
                          fallbackAsset: AppAssets.avatarPlace,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: 212.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chimo.image(
                              AppAssets.giftWallCardLevelTag(level),
                              width: 73.w,
                              height: 14.w,
                            ),
                            2.vGap,
                            CMText.text(
                              item.name,
                            ).setSpSize(13).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                            1.vGap,
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CMText.text(
                                  '${item.gainedNum}/${item.totalCollectionNum}',
                                ).setSpSize(11),
                                if (unlock)
                                  Padding(
                                    padding: EdgeInsets.only(left: 2.w),
                                    child: CMText.text(
                                      'Ready',
                                    ).setSpSize(9).setWeight(.w500).setColor(AppColors.white50),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .setSize(width: 158.w, height: 278.w)
                .setBackground(AppColors.purple14102B)
                .setRadius(12.w),
            Chimo.image(
              AppAssets.giftWallCardItemBg,
              width: 166.w,
              height: 312.w,
              fit: BoxFit.cover,
            ),
          ],
        ),
      ),
    ).setOnTap(onTap);
  }
}

/// 卡片大图框。对齐 oumi `GWCardInfo`。
class GiftWallCardFrame extends StatelessWidget {
  const GiftWallCardFrame({super.key, required this.url, required this.width});

  final String url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scale = width / 310.w;
    // 边框图比内容区高，用固定外框避免 Stack 被撑到 508.w 挤垮下方列表。
    return SizedBox(
      width: 310.w * scale,
      height: 442.w * scale,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          CmWidget()
              .setSize(width: 296.w * scale, height: 442.w * scale)
              .setBackground(AppColors.purple14102B)
              .setRadius(12.w),
          Chimo.image(url, width: 296.w * scale, height: 412.w * scale, fit: BoxFit.cover),
          Chimo.image(
            AppAssets.giftWallCardDetailBorder,
            width: 310.w * scale,
            height: 508.w * scale,
            fit: BoxFit.fill,
          ),
        ],
      ),
    );
  }
}

String giftWallCardEffectCacheKey(int cardId) => StorageKeys.giftWallCardEffect(cardId);

bool giftWallCardEffectShouldShow(int cardId) {
  final key = giftWallCardEffectCacheKey(cardId);
  if (AppStorage.getBool(AppStorage.cache, key)) return false;
  AppStorage.setBool(AppStorage.cache, key, true);
  return true;
}

/// 可激活卡片弹窗。对齐 oumi `GWCardUnlockDialog`。
Future<void> showGiftWallCardUnlockDialog(
  CardInfo info, {
  required Future<void> Function() onActive,
}) {
  return Get.dialog(
    Dialog(
      backgroundColor: AppColors.black.withValues(alpha: 0.7),
      insetPadding: EdgeInsets.zero,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Chimo.image(AppAssets.giftWallCardSuccessBg, width: 375.w, height: 500.w),
          Positioned(top: 66.w, right: 60.w, child: Chimo.image(AppAssets.giftWallCardSuccessTips)),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              16.vGap,
              CMText.text('Congratulations!').setSpSize(24).setWeight(.w800).setFontStyle(.italic),
              4.vGap,
              CMText.text(
                'You unlocked ${info.name}',
              ).setSpSize(18).setWeight(.w800).setFontStyle(.italic),
              GiftWallCardFrame(url: info.icon, width: 220.w),
              10.vGap,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 45.w),
                child: CMText.text(
                  'Activate ${info.name} to show it on your profile',
                ).setSpSize(13).setTextAlign(.center),
              ),
              24.vGap,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CmWidget(child: CMText.text('Later').setSpSize(16).setWeight(.w600))
                      .setSize(width: 148.w, height: 48.w)
                      .setAlignment(Alignment.center)
                      .setBorder(Border.all(color: AppColors.white, width: 1.w))
                      .setRadius(24.w)
                      .setOnTap(Get.back),
                  16.hGap,
                  CmButton(
                        CMText.text(
                          'Activate',
                        ).setSpSize(16).setWeight(.w600).setColor(AppColors.black1F2518),
                      )
                      .setSize(width: 148, height: 48)
                      .setGradient(AppColors.primaryGradient)
                      .setRadius(24.w)
                      .setOnTap(() async {
                        Get.back();
                        await onActive();
                      }),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
    barrierDismissible: true,
    useSafeArea: false,
  );
}

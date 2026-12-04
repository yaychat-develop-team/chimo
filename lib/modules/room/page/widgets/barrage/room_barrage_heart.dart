import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../../../common/widgets/gender_age_chip.dart';
import '../../../../../modules/heart_link/widgets/heart_link_secret_card_dialog.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

/// 公屏 HeartLink 神秘卡。对齐 joyride `RoomHeartMsgItemBuilder`。
class RoomBarrageHeartBody extends StatelessWidget {
  const RoomBarrageHeartBody({super.key, required this.host});

  final RoomBarrageHost host;

  @override
  Widget build(BuildContext context) {
    final heart = host.message.heart;
    if (heart == null) return const SizedBox.shrink();
    final male = heart.gender.trim().toLowerCase() == 'male';

    return CmWidget(
      child: Stack(
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Chimo.image(
              heart.photo,
              width: 220,
              height: 138,
              fit: BoxFit.fill,
              fallbackAsset: AppAssets.avatarPlace,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.black.withValues(alpha: 0), AppColors.black],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                      gradient: AppColors.roomHeartBadge,
                    ),
                    child: CMText.text('HeartLink Card').setSpSize(12).setWeight(.w600),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Flexible(
                          child: CMText.text(
                            heart.name,
                          ).setSpSize(14).setWeight(.w700).setMaxLines(1).setOverflow(.ellipsis),
                        ),
                        if (heart.gender.trim().isNotEmpty && heart.age > 0) ...[
                          4.hGap,
                          GenderAgeChip(isMale: male, age: heart.age),
                        ],
                      ],
                    ),
                  ),
                  4.vGap,
                  Container(
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(),
                      color: AppColors.white10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chimo.image(AppAssets.telegramIcon, height: 18, fit: BoxFit.fitHeight),
                        3.hGap,
                        CMText.text('Telegram:').setSpSize(10).setWeight(.w400),
                        CMText.text('****').setSpSize(10).setWeight(.w700).setFontStyle(.italic),
                        10.hGap,
                        Chimo.image(
                          AppAssets.lockIcon,
                          width: 12,
                          fit: BoxFit.fitWidth,
                          color: AppColors.yellowFFE24B,
                        ),
                        3.hGap,
                        CMText.text(
                          'Locked',
                        ).setSpSize(10).setWeight(.w400).setColor(AppColors.yellowFFE24B),
                        10.hGap,
                      ],
                    ),
                  ),
                  12.vGap,
                  GestureDetector(
                    onTap: () {
                      if (heart.gsUid > 0) {
                        HeartLinkSecretCardDialog.show(heart.gsUid, source: 1);
                      }
                    },
                    child: Container(
                      height: 28,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: const ShapeDecoration(
                        shape: StadiumBorder(),
                        gradient: AppColors.primaryGradient,
                        // color: AppColors.white,
                      ),
                      child: ShaderMask(
                        shaderCallback: (rect) => AppColors.primaryGradient.createShader(rect),
                        child: CMText.text(
                          'Spark or Skip',
                        ).setSpSize(13).setWeight(.w600).setColor(AppColors.black1F2518),
                      ),
                    ),
                  ),
                  8.vGap,
                ],
              ),
            ),
          ),
        ],
      ),
    ).setSize(width: 220, height: 138).setRadius(8);
  }
}

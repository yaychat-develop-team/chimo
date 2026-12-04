import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 列表上方推广横幅（Figma 39:428 / Group 7463）。
/// 渐变胶囊 + 手势/Hi 插图 + 文案 + 关闭。
class ChatsPromoBanner extends StatelessWidget {
  const ChatsPromoBanner({super.key, this.onTap, this.onClose});

  final VoidCallback? onTap;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 6,
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.only(left: 82, right: 36),
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CMText.text('Your Adventure Awaits')
                          .setSpSize(13)
                          .setWeight(.w700)
                          .setColor(AppColors.black1C1C1E)
                          .setHeight(1.2),
                      2.vGap,
                      CMText.text('Complete your info, get more friends!')
                          .setSpSize(11)
                          .setWeight(.w500)
                          .setColor(AppColors.black1C1C1E)
                          .setHeight(1.2),
                    ],
                  ),
                ),
              ),
              // 伸出的手（48×42）。
              Positioned(
                left: 24,
                top: 12,
                child: Chimo.image(
                  AppAssets.msgPromoHand,
                  width: 48,
                  height: 42,
                  fit: BoxFit.contain,
                ),
              ),
              // 手上方的 Hi 气泡。
              Positioned(
                left: 52,
                top: 0,
                child: Chimo.image(
                  AppAssets.msgPromoHi,
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
              ),
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: CmWidget(
                  child: Center(
                    child: Chimo.image(
                      AppAssets.msgPromoClose,
                      width: 8,
                      height: 8,
                      fit: BoxFit.contain,
                    ),
                  ),
                ).setSize(width: 32).setOnTap(onClose),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

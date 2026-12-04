import 'package:flutter/material.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/extensions/wire_view.dart';
import '../../../../common/models/server_client/user.pb.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/widgets/app_image.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 顶部资料卡：头像 / 昵称 / Manage Honors / Earned 计数。
class HonorProfileCard extends StatelessWidget {
  const HonorProfileCard({
    super.key,
    required this.profile,
    required this.earnedCount,
    this.showManage = false,
    this.onManageTap,
  });

  final User? profile;
  final int earnedCount;
  final bool showManage;
  final VoidCallback? onManageTap;

  static const double _avatar = 52;
  static const double _earnedW = 78;
  static const double _earnedH = 46;

  @override
  Widget build(BuildContext context) {
    final name = (profile?.nickname.trim().isNotEmpty == true) ? profile!.nickname : 'User';
    final avatar = profile?.shownAvatar ?? '';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: AppImage.decorationImage(AppAssets.honorHeaderCardBg, fit: BoxFit.cover),
      ),
      child: Row(
        children: [
          Container(
            width: _avatar,
            height: _avatar,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white18, width: 1.5),
            ),
            child: ClipOval(
              child: AppImage.avatar(avatar, fallbackAsset: AppAssets.avatarPlace, size: _avatar),
            ),
          ),
          12.hGap,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                CMText.text(name)
                    .setSpSize(17)
                    .setWeight(.w700)
                    .setHeight(1.15)
                    .setMaxLines(1)
                    .setOverflow(.ellipsis),
                if (showManage) ...[
                  6.vGap,
                  CmWidget(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CMText.text('Manage Honors')
                            .setSpSize(12)
                            .setWeight(.w500)
                            .setColor(AppColors.gray9A9A9A)
                            .setHeight(1.2),
                        1.hGap,
                        Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.gray9A9A9A),
                      ],
                    ),
                  ).setOnTap(onManageTap),
                ],
              ],
            ),
          ),
          CmWidget()
              .setSize(width: 1, height: 40)
              .setMargin(const EdgeInsets.symmetric(horizontal: 10))
              .setBackground(AppColors.white20),
          SizedBox(
            width: _earnedW,
            height: _earnedH,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: Chimo.image(AppAssets.honorEarnedBg, fit: BoxFit.contain)),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CMText.text('$earnedCount')
                        .setSpSize(26)
                        .setWeight(.w800)
                        .setColor(AppColors.yellowFFD400)
                        .setHeight(1)
                        .setLetterSpacing(-0.5),
                    2.vGap,
                    CMText.text('Earned')
                        .setSpSize(10)
                        .setWeight(.w600)
                        .setColor(AppColors.yellowFFD400)
                        .setHeight(1.2),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

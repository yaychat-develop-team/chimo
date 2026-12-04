import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import '../../../../common/extensions/wire_view.dart';
import '../../../../common/models/server_client/user.pb.dart';
import '../../../../common/widgets/app_image.dart';
import '../../../../common/utils/app_toast.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 上方头像；下方一行：左侧名称 + ID，右侧 My Profile。
class MeProfileHeader extends StatelessWidget {
  const MeProfileHeader({super.key, required this.profile, this.onProfileTap, this.onAvatarTap});

  final User profile;
  final VoidCallback? onProfileTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onAvatarTap ?? onProfileTap,
            child: Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: ClipOval(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage.avatar(
                      profile.shownAvatar,
                      fallbackAsset: AppAssets.avatarPlace,
                      size: 80.w,
                    ),
                    if (profile.avatarAudit.trim().isNotEmpty)
                      ColoredBox(
                        color: Colors.black.withValues(alpha: 0.5),
                        child: Center(
                          child: CMText.text(
                            'Under review',
                          ).setSpSize(12).setHeight(1.1).setTextAlign(.center),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          12.vGap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text(profile.nickname.isEmpty ? 'User' : profile.nickname)
                        .setSpSize(20)
                        .setWeight(.w800)
                        .setHeight(1.1)
                        .setMaxLines(1)
                        .setOverflow(.ellipsis),
                    4.vGap,
                    CmWidget(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CMText.text('ID:${profile.uid}')
                              .setSpSize(12)
                              .setWeight(.w500)
                              .setColor(AppColors.gray9A9A9A)
                              .setHeight(1.2),
                          4.hGap,
                          Chimo.image(AppAssets.mineCopy, width: 12, height: 12),
                        ],
                      ),
                    ).setOnTap(() => _copyId(context)),
                  ],
                ),
              ),
              8.hGap,
              CmButton(
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CMText.text('My Profile').setSpSize(11).setWeight(.w600).setHeight(1),
                    2.hGap,
                    Icon(Icons.chevron_right_rounded, size: 14, color: AppColors.white),
                  ],
                ),
                width: 84,
                height: 24,
                background: AppColors.black2A2A2A,
                borderRadius: BorderRadius.circular(12),
                onTap: onProfileTap ?? onAvatarTap,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copyId(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: profile.uid));
    if (!context.mounted) return;
    AppToast.info('Saved to the clipboard');
  }
}

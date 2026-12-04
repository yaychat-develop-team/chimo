import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../app/app_jumper.dart';
import '../../../../../app/chimo_api.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/mass.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/utils/app_toast.dart';
import '../../../../../common/widgets/app_global_notice.dart';
import 'package:chimo/common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// GS 侧派单房邀请浮层。对齐 joyride `InviteRoomNotice`。
abstract final class RomanceInviteRoomNotice {
  static Future<void> show(InviteInfo info) {
    return AppGlobalNotice.show(
      widget: _InviteCard(info: info),
      level: AppGlobalNotice.romanceInviteLevel,
      durationSeconds: 30,
      dismissOnBarrier: false,
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.info});

  final InviteInfo info;

  Future<void> _handle(int result) async {
    final res = await ChimoApis.romance.handleDispatch(dispatchId: info.dispatchId, result: result);
    if (!res.ok) {
      AppToast.info(res.message.isEmpty ? 'Request failed' : res.message);
      return;
    }
    AppGlobalNotice.dismiss();
    if (result == 1) {
      final rid = info.roomId.toInt();
      if (rid > 0) await AppJumper.toRoom(rid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 343.w,
      height: 149.w,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AppImage.providerOf(AppAssets.romanceNoticeBg)!,
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 24.w,
            child: Center(
              child: CMText.text(
                'Assignment Room',
              ).setSpSize(12).setWeight(.w800).setColor(AppColors.pinkFF5BA8).setFontStyle(.italic),
            ),
          ),
          10.vGap,
          CMText.text('New users are in the room!').setSpSize(16).setWeight(.w700),
          3.vGap,
          CMText.text(
            'Come say hi and show your vibe.',
          ).setSpSize(12).setWeight(.w400).setColor(AppColors.white70),
          16.vGap,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionBtn(label: 'Reject', filled: false, onTap: () => _handle(0)),
              16.hGap,
              _ActionBtn(label: 'Join Now', filled: true, onTap: () => _handle(1)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.label, required this.filled, required this.onTap});

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmButton(
      CMText.text(
        label,
      ).setSpSize(16).setWeight(.w600).setColor(filled ? AppColors.pinkFF5BA8 : AppColors.white),
      width: 139,
      height: 36,
      background: filled ? AppColors.white : AppColors.white10,
      borderRadius: BorderRadius.circular(18.w),
      border: filled ? null : Border.all(color: AppColors.white),
      onTap: onTap,
    );
  }
}

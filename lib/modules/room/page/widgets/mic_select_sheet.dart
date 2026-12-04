import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../app/app_jumper.dart';
import '../../../../common/constants/app_assets.dart';
import '../../../../common/extensions/wire_view.dart';
import '../../../../common/models/server_client/rtc.pb.dart';
import '../../../../common/models/server_client/user.pb.dart';
import '../../../../common/theme/app_bottom_sheet.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/utils/app_toast.dart';
import '../../../../common/utils/chimo.dart';
import '../../../../common/widgets/app_blur_backdrop.dart';
import '../../service/room_service.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/theme/cm_button.dart';

/// 抱上麦选位。UI 对齐 Cosmic Lounge 设计图；逻辑对齐 joyride `MicSelectPage`。
class MicSelectSheet extends StatefulWidget {
  const MicSelectSheet({super.key, required this.profile});

  final User profile;

  static Future<void> show({required User profile}) {
    return AppBottomSheet.show<void>(
      isScrollControlled: true,
      child: MicSelectSheet(profile: profile),
    );
  }

  @override
  State<MicSelectSheet> createState() => _MicSelectSheetState();
}

class _MicSelectSheetState extends State<MicSelectSheet> {
  /// 默认选表演者，对齐设计图选中态。
  QueueType _type = QueueType.CAR_OWNER_QUEUE;
  var _busy = false;

  RoomService? get _room => RoomService.findOrNull();

  User get _profile => widget.profile;

  Future<void> _confirm() async {
    final room = _room;
    if (room == null || _busy) return;
    setState(() => _busy = true);
    final failure = await room.grantTypeOnMic(uid: _profile.id.toInt(), type: _type);
    if (mounted) setState(() => _busy = false);
    if (failure != null) {
      AppToast.error(failure);
      return;
    }
    AppJumper.back();
    AppToast.info('Done');
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AppBlurBackdrop(
      blur: 28,
      color: AppColors.black111DE5.withValues(alpha: 0.92),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 16.w + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 28.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CMText.text('Mic Queue').setSpSize(17).setWeight(.w700).setHeight(1.2),
                  Positioned(
                    right: 0,
                    child: CmWidget(
                      child: Icon(Icons.close, size: 22.w, color: AppColors.white70),
                    ).setPadding(EdgeInsets.all(4.w)).setOnTap(AppJumper.back),
                  ),
                ],
              ),
            ),
            16.vGap,
            CmWidget(
                  child: Row(
                    children: [
                      _AvatarWithGender(profile: _profile),
                      12.hGap,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CMText.text(_profile.nickname)
                                .setSpSize(15)
                                .setWeight(.w600)
                                .setHeight(1.2)
                                .setMaxLines(1)
                                .setOverflow(.ellipsis),
                            4.vGap,
                            CMText.text('ID: ${_profile.uid}')
                                .setSpSize(12)
                                .setWeight(.w500)
                                .setColor(AppColors.gray9A9A9A)
                                .setHeight(1.2),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .setPadding(EdgeInsets.all(12.w))
                .setBackground(AppColors.white.withValues(alpha: 0.06))
                .setRadius(16.r),
            20.vGap,
            CMText.text('Assign Mic Type').setSpSize(14).setWeight(.w600).setHeight(1.2),
            12.vGap,
            Row(
              children: [
                Expanded(
                  child: _TypeCard(
                    label: 'Performers',
                    selected: _type == QueueType.CAR_OWNER_QUEUE,
                    avatar: _profile.avatar,
                    onTap: () => setState(() => _type = QueueType.CAR_OWNER_QUEUE),
                  ),
                ),
                12.hGap,
                Expanded(
                  child: _TypeCard(
                    label: 'Audience',
                    selected: _type == QueueType.COMMON_QUEUE,
                    avatar: _profile.avatar,
                    onTap: () => setState(() => _type = QueueType.COMMON_QUEUE),
                  ),
                ),
              ],
            ),
            28.vGap,
            CmButton(
                  CMText.text(
                    'Confirm',
                  ).setSpSize(16).setWeight(.w700).setColor(AppColors.black1C1C1E).setHeight(1),
                )
                .setHeight(48)
                .setGradient(AppColors.primaryGradient)
                .setBorderRadius(BorderRadius.circular(24.r))
                .setOpacity(_busy ? 0.55 : 1)
                .setOnTap(_busy ? null : _confirm),
          ],
        ),
      ),
    );
  }
}

class _AvatarWithGender extends StatelessWidget {
  const _AvatarWithGender({required this.profile});

  final User profile;

  @override
  Widget build(BuildContext context) {
    final size = 48.w;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: Chimo.image(
              profile.avatar,
              fallbackAsset: AppAssets.avatarPlace,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
          if (profile.genderKnown)
            Positioned(
              right: -1.w,
              bottom: -1.w,
              child: Container(
                width: 16.w,
                height: 16.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: profile.male ? AppColors.blue4F8BFF : AppColors.pinkFF5BA8,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.black1C1C1E, width: 1.5),
                ),
                child: Chimo.image(
                  profile.male ? AppAssets.genderMan : AppAssets.genderWoman,
                  width: 9.w,
                  height: 9.w,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.label,
    required this.selected,
    required this.avatar,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final String avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected)
                Chimo.image(
                  avatar,
                  fallbackAsset: AppAssets.avatarPlace,
                  width: 48.w,
                  height: 48.w,
                  fit: BoxFit.cover,
                  circle: true,
                )
              else
                Chimo.image(AppAssets.roomSeatEmpty, width: 48.w, height: 48.w),
              10.vGap,
              CMText.text(label)
                  .setSpSize(13)
                  .setWeight(.w600)
                  .setColor(selected ? AppColors.green00F875 : AppColors.white70)
                  .setHeight(1.2),
            ],
          ),
        )
        .setSize(height: 108.w)
        .setBackground(AppColors.white.withValues(alpha: 0.06))
        .setRadius(16.r)
        .setBorder(
          Border.all(
            color: selected ? AppColors.green00F875 : AppColors.white.withValues(alpha: 0.08),
            width: 0.5,
          ),
        )
        .setOnTap(onTap);
  }
}

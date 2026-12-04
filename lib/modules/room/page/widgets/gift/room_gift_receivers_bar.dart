import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/widgets/app_image.dart';
import '../../../model/room_gift_receiver.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

/// 房间礼物面板顶部 To 多选（对齐 joyride showUserList）。
class RoomGiftReceiversBar extends StatelessWidget {
  const RoomGiftReceiversBar({
    super.key,
    required this.receivers,
    required this.selectedUids,
    required this.allSelected,
    required this.onToggleUser,
    required this.onToggleAll,
  });

  final List<RoomGiftReceiver> receivers;
  final Set<String> selectedUids;
  final bool allSelected;
  final ValueChanged<String> onToggleUser;
  final VoidCallback onToggleAll;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Row(
          children: [
            CMText.text('To').setSpSize(14).setWeight(.w500),
            10.hGap,
            Expanded(
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: receivers.length,
                  separatorBuilder: (_, _) => 10.hGap,
                  itemBuilder: (context, index) {
                    final user = receivers[index];
                    final selected = selectedUids.contains(user.uid);
                    return GestureDetector(
                      onTap: () => onToggleUser(user.uid),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected ? AppColors.green29EEAA : Colors.transparent,
                                  width: 1,
                                ),
                              ),
                              child: AppImage.avatar(user.avatar, size: 33),
                            ),
                            if (selected)
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: Chimo.image(
                                  AppAssets.roomGiftSelected,
                                  width: 14,
                                  height: 14,
                                  fit: BoxFit.contain,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            8.hGap,
            CmWidget(
                  child: CMText.text(allSelected ? 'Cancel' : 'All')
                      .setSpSize(13)
                      .setWeight(.w500)
                      .setColor(AppColors.white.withValues(alpha: 0.85)),
                )
                .setSize(height: 28.w)
                .setPadding(const EdgeInsets.symmetric(horizontal: 14))
                .setAlignment(Alignment.center)
                .setBackground(AppColors.white12)
                .setRadius(14.r)
                .setOnTap(onToggleAll),
          ],
        ),
      ),
    );
  }
}

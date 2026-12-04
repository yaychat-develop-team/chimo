import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/utils/chimo.dart';
import '../../../../common/utils/text_fmt.dart';
import '../../service/room_service.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../common/theme/cm_widget.dart';

/// 房间顶栏。名称条、热度、缩小，以及下方公告 / 更多房间，都是同一套半透明胶囊。
///
/// 头像 / 热度等会随 socket 变，这里自己 [Obx]，不依赖外层快照传值。
class RoomTopBar extends StatelessWidget {
  const RoomTopBar({
    super.key,
    required this.roomId,
    required this.onSave,
    required this.onBulletin,
    required this.onMoreRooms,
    required this.onRank,
    required this.onAudience,
    required this.onScale,
    this.extraPills = const [],
  });

  final int roomId;
  final VoidCallback onSave;
  final VoidCallback onBulletin;
  final VoidCallback onMoreRooms;

  /// giftRank 头像 → Top Givers。
  final VoidCallback onRank;

  /// 热度胶囊 → Room Members（保留原人数位点击入口）。
  final VoidCallback onAudience;
  final VoidCallback onScale;

  /// 插在「Room Bulletin」与 More Rooms 之间（如 CP Heart List）。
  final List<Widget> extraPills;

  static const double _chip = 22;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Obx(() {
        final service = RoomService.findOrNull();
        final title = service?.title.value ?? '';
        final cover = service?.cover.value ?? '';
        final saved = service?.saved.value ?? false;
        final hot = service?.hot.value ?? 0;
        // 读 length 保证 RxList 变更被订阅；再拷一份给 UI。
        final avatarCount = service?.audience.length ?? 0;
        final avatars = avatarCount == 0 ? const <String>[] : List<String>.from(service!.audience);
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _roomChip(title: title, cover: cover, saved: saved),
                ),
                8.hGap,
                _faces(avatars),
                6.hGap,
                _hot(hot),
                6.hGap,
                _scale(),
              ],
            ),
            10.vGap,
            Row(
              children: [
                _pill(
                  onTap: onBulletin,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chimo.image(AppAssets.roomBulletin, width: 14, height: 14),
                      4.hGap,
                      CMText.text('Bulletin').setSpSize(11),
                    ],
                  ),
                ),
                ..._spacedExtraPills(),
                const Spacer(),
                _pill(
                  onTap: onMoreRooms,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CMText.text('More Rooms').setSpSize(11).setWeight(.w400),
                      6.hGap,
                      Chimo.image(AppAssets.roomArrowRight, width: 6, height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _roomChip({required String title, required String cover, required bool saved}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // padding10 + cover36 + gap8；未收藏再加 gap8 + Save≈72。
        final reserved = 54.0 + (saved ? 0 : 80);
        final titleMax = (constraints.maxWidth - reserved).clamp(0.0, constraints.maxWidth);
        return Align(
          alignment: Alignment.centerLeft,
          child:
              CmWidget(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _cover(cover),
                        8.hGap,
                        if (titleMax > 0)
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: titleMax),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CMText.text(title)
                                    .setSpSize(13)
                                    .setWeight(.w700)
                                    .setHeight(1.1)
                                    .setMaxLines(1)
                                    .setOverflow(.ellipsis),
                                CMText.text('ID: $roomId')
                                    .setSpSize(11)
                                    .setColor(AppColors.white60)
                                    .setHeight(1.15)
                                    .setMaxLines(1)
                                    .setOverflow(.ellipsis),
                              ],
                            ),
                          ),
                        if (!saved) ...[8.hGap, _save()],
                      ],
                    ),
                  )
                  .setSize(height: 42.w)
                  .setPadding(const EdgeInsets.fromLTRB(4, 4, 6, 4))
                  .setBackground(Colors.black.withValues(alpha: 0.3))
                  .setRadius(22),
        );
      },
    );
  }

  Widget _cover(String cover) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: cover.trim().isEmpty
          ? const ColoredBox(color: AppColors.white18, child: SizedBox(width: 36, height: 36))
          : Chimo.image(cover, width: 36, height: 36, fit: BoxFit.cover),
    );
  }

  Widget _save() {
    return CmWidget(
          child: CMText.text('Save').setSpSize(13).setWeight(.w700).setColor(AppColors.black1F2518),
        )
        .setSize(height: 30)
        .setPadding(const EdgeInsets.symmetric(horizontal: 14))
        .setAlignment(Alignment.center)
        .setBackground(AppColors.green29EEAA)
        .setRadius(15)
        .setOnTap(onSave);
  }

  Widget _faces(List<String> avatars) {
    final faces = avatars.where((item) => item.trim().isNotEmpty).take(3).toList();
    if (faces.isEmpty) return const SizedBox.shrink();
    // 对齐设计稿：头像 24，约 20% 层叠；王冠挂在圈右上。
    const size = 24.0;
    const step = 19.0;
    const crown = 11.0;
    return GestureDetector(
      onTap: onRank,
      child: SizedBox(
        width: size + step * (faces.length - 1) + 2,
        height: size + 2,
        child: Stack(
          clipBehavior: Clip.none,
          children: faces.indexed.toList().reversed.map((entry) {
            final i = entry.$1;
            return Positioned(
              left: i * step,
              bottom: 0,
              child: SizedBox(
                width: size + 2,
                height: size + 2,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _kingColor(i), width: 1.5),
                        ),
                        child: ClipOval(
                          child: Chimo.image(
                            faces[i],
                            width: size,
                            height: size,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: -1,
                      child: Chimo.image(
                        AppAssets.roomKing,
                        width: crown,
                        height: crown,
                        color: _kingColor(i),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// giftRank 1/2/3：金 / 青 / 铜，对齐 Cosmic Lounge 设计稿。
  Color _kingColor(int rank) {
    switch (rank) {
      case 0:
        return AppColors.yellowFFC83D;
      case 1:
        return AppColors.cyan67D6F6;
      default:
        return AppColors.orangeDC9260;
    }
  }

  /// 热度值放在原在线人数位置。
  Widget _hot(int hot) {
    return _pill(
      onTap: onAudience,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chimo.image(AppAssets.roomFire, width: 14, height: 14),
          4.hGap,
          CMText.text(TextFmt.roomCount(hot)).setSpSize(13).setWeight(.w600),
        ],
      ),
    );
  }

  Widget _scale() {
    return GestureDetector(
      onTap: onScale,
      child: SizedBox(
        width: 30.w,
        height: 30.w,
        child: Container(
          width: _chip.w,
          height: _chip.w,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.black30, shape: BoxShape.circle),
          child: Chimo.image(AppAssets.roomScale, width: 16, height: 16),
        ),
      ),
    );
  }

  Widget _pill({VoidCallback? onTap, required Widget child}) {
    return CmWidget(child: child)
        .setSize(height: _chip.w)
        .setPadding(const EdgeInsets.symmetric(horizontal: 8))
        .setAlignment(Alignment.center)
        .setBackground(AppColors.black30)
        .setRadius(_chip / 2)
        .setOnTap(onTap);
  }

  /// Bulletin 与 More Rooms 之间的额外胶囊，前面各带 8 间距。
  List<Widget> _spacedExtraPills() {
    final widgets = <Widget>[];
    for (final pill in extraPills) {
      widgets.add(8.hGap);
      widgets.add(pill);
    }
    return widgets;
  }
}

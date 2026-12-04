import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../app/app_jumper.dart';
import '../../../../common/constants/app_assets.dart';
import '../../../../common/models/server_client/rtc.pb.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/utils/chimo.dart';
import '../../../../common/widgets/app_blur_backdrop.dart';
import '../../logic/room_rank_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/theme/cm_button.dart';

/// 抱上麦选空位。对齐 joyride `MicSelectPage` 非拍卖态（麦位网格选位）。
Future<int?> showMicSeatPickSheet({
  required SimpleChannelUser user,
  required List<int> emptyPositions,
}) {
  if (emptyPositions.isEmpty) return Future.value(null);
  if (emptyPositions.length == 1) return Future.value(emptyPositions.first);
  return Get.bottomSheet<int>(
    _MicSeatPickSheet(user: user, empties: emptyPositions),
    isScrollControlled: true,
  );
}

class _MicSeatPickSheet extends StatefulWidget {
  const _MicSeatPickSheet({required this.user, required this.empties});

  final SimpleChannelUser user;
  final List<int> empties;

  @override
  State<_MicSeatPickSheet> createState() => _MicSeatPickSheetState();
}

class _MicSeatPickSheetState extends State<_MicSeatPickSheet> {
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.empties.first;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // final maxH = MediaQuery.sizeOf(context).height * 0.55;
    final name = widget.user.nickname.trim();
    final avatar = widget.user.avatar.trim();
    final uid = widget.user.id.toInt();
    final male = RoomRankLogic.isMale(widget.user);

    return AppBlurBackdrop(
      blur: 28,
      color: AppColors.black111DE5.withValues(alpha: 0.92),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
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
                    CMText.text('Assign Mic').setSpSize(17).setWeight(.w700).setHeight(1.2),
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
                        _Avatar(url: avatar, male: male),
                        12.hGap,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CMText.text(name.isEmpty ? 'User' : name)
                                  .setSpSize(15)
                                  .setWeight(.w600)
                                  .setHeight(1.2)
                                  .setMaxLines(1)
                                  .setOverflow(.ellipsis),
                              4.vGap,
                              CMText.text('ID: $uid')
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
              16.vGap,
              CMText.text('Select empty seat').setSpSize(14).setWeight(.w600).setHeight(1.2),
              12.vGap,
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: widget.empties.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 12.w,
                    crossAxisSpacing: 12.w,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (context, index) {
                    final pos = widget.empties[index];
                    final selected = pos == _selected;
                    return CmWidget(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56.w,
                            height: 56.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? AppColors.green29EEAA
                                    : AppColors.white.withValues(alpha: 0.12),
                                width: selected ? 2 : 1,
                              ),
                              color: AppColors.white.withValues(alpha: 0.06),
                            ),
                            child: selected
                                ? ClipOval(
                                    child: Chimo.image(
                                      avatar,
                                      fallbackAsset: AppAssets.avatarPlace,
                                      width: 52.w,
                                      height: 52.w,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Chimo.image(AppAssets.roomSeatEmpty),
                          ),
                          6.vGap,
                          CMText.text(pos == 0 ? 'Host' : 'Mic $pos')
                              .setSpSize(12)
                              .setWeight(.w600)
                              .setColor(
                                selected
                                    ? AppColors.green29EEAA
                                    : AppColors.white.withValues(alpha: 0.7),
                              )
                              .setHeight(1.1)
                              .setMaxLines(1)
                              .setOverflow(.ellipsis),
                        ],
                      ),
                    ).setOnTap(() => setState(() => _selected = pos));
                  },
                ),
              ),
              20.vGap,
              CmButton(
                    CMText.text(
                      'Confirm',
                    ).setSpSize(16).setWeight(.w700).setColor(AppColors.black1C1C1E).setHeight(1),
                  )
                  .setHeight(48)
                  .setGradient(AppColors.primaryGradient)
                  .setBorderRadius(BorderRadius.circular(24.r))
                  .setOnTap(() => AppJumper.back(result: _selected)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.male});

  final String url;
  final bool male;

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
              url,
              fallbackAsset: AppAssets.avatarPlace,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: -1.w,
            bottom: -1.w,
            child: Chimo.image(
              male ? AppAssets.roomMale : AppAssets.roomFemale,
              width: 14.w,
              height: 14.w,
            ),
          ),
        ],
      ),
    );
  }
}

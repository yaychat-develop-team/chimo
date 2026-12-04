import 'dart:math';
import 'dart:ui';

import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/models/server_client/home_page/home_page_main.pb.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 房间卡片：背景、房名、房主、标签，以及在房头像。
class RoomItemCard extends StatelessWidget {
  const RoomItemCard({super.key, required this.room, required this.onTap});

  final HomeRoomItem room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final story = room.hasStoryInfo();
    final hasRoomBg = room.cardBackgroundUrl.isNotEmpty;
    final roomBg = story
        ? room.storyInfo.indexCover
        : hasRoomBg
        ? room.cardBackgroundUrl
        : AppAssets.homeRoomBg;
    final title = story ? room.storyInfo.name : room.name;
    final owner = room.roomOwnerName.length > 15
        ? room.roomOwnerName.substring(0, 15)
        : room.roomOwnerName;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: hasRoomBg ? 153.w : 150.w,
        margin: EdgeInsets.only(
          bottom: 12.w,
          left: hasRoomBg ? 13.w : 16.w,
          right: hasRoomBg ? 13.w : 16.w,
        ),
        padding: EdgeInsets.only(
          left: hasRoomBg ? 23.w : 20.w,
          top: hasRoomBg ? 15.w : 12.w,
          right: hasRoomBg ? 23.w : 20.w,
          bottom: 16.w,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.w),
          image: Chimo.decorationImage(
            roomBg.isEmpty ? AppAssets.homeRoomBg : roomBg,
            fit: BoxFit.fill,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chimo.image(AppAssets.roomFloatWave, width: 14, height: 14),
                5.hGap,
                Expanded(
                  child: CMText.text(
                    title.isEmpty ? 'Room' : title,
                  ).setSpSize(16).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                ),
                if (owner.isNotEmpty) ...[
                  5.hGap,
                  CMText.text(owner).setSpSize(12).setWeight(.w500).setMaxLines(1),
                ],
                if (room.roomOwnerAvatar.isNotEmpty) ...[
                  4.hGap,
                  Chimo.image(
                    room.roomOwnerAvatar,
                    width: 20,
                    height: 20,
                    circle: true,
                    borderColor: AppColors.white,
                  ),
                ],
              ],
            ),
            if (story)
              CMText.text(
                room.storyInfo.introduction,
              ).setSpSize(11).setWeight(.w500).setMaxLines(2).setOverflow(.ellipsis)
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (room.label.isNotEmpty)
                    Container(
                      margin: EdgeInsets.only(top: 3.w),
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 1.w),
                      decoration: const ShapeDecoration(
                        shape: StadiumBorder(),
                        color: AppColors.green1FC0F600,
                      ),
                      child: CMText.text(
                        room.label,
                      ).setSpSize(12).setWeight(.w500).setColor(AppColors.greenC7EF4C),
                    ),
                  if (room.crownUid.toInt() != 0 && room.crownName.isNotEmpty) ...[
                    4.hGap,
                    Flexible(
                      child: Container(
                        margin: EdgeInsets.only(top: 3.w),
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.w),
                        decoration: const ShapeDecoration(
                          shape: StadiumBorder(),
                          color: AppColors.white20,
                        ),
                        child: CMText.text(
                          'Room Naming · ${room.crownName}',
                        ).setSpSize(12).setWeight(.w500).setMaxLines(1).setOverflow(.ellipsis),
                      ),
                    ),
                  ],
                ],
              ),
            const Spacer(),
            if (room.userList.isNotEmpty)
              Align(alignment: Alignment.center, child: _userList(room.userList)),
          ],
        ),
      ),
    );
  }

  Widget _userList(List<HomeRoomItemUserList> users) {
    final count = users.length;
    final shown = min(count, 6);
    return ClipRRect(
      borderRadius: BorderRadius.circular(30.w),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: ColoredBox(
          color: AppColors.white20,
          child: SizedBox(
            height: 60.w,
            width: 34.w * shown + 26.w,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: List.generate(shown, (i) {
                return Positioned(
                  left: 8.w + 34.w * i,
                  child: i == 5 && count > 6
                      ? Container(
                          width: 44.w,
                          height: 44.w,
                          alignment: Alignment.center,
                          decoration: const ShapeDecoration(
                            shape: StadiumBorder(),
                            color: AppColors.white,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CMText.text(
                                '$count+',
                              ).setSpSize(12).setWeight(.w600).setColor(AppColors.black111111),
                              CMText.text(
                                'In Room',
                              ).setSpSize(8).setWeight(.w400).setColor(AppColors.black50),
                            ],
                          ),
                        )
                      : Chimo.image(
                          users[i].icon,
                          width: 42,
                          height: 42,
                          circle: true,
                          borderColor: AppColors.white,
                        ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

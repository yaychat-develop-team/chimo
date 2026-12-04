import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/models/server_client/group/group.pb.dart';
import '../../../../../common/widgets/group_level_badge.dart';
import 'group_desc_toggle_chip.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 群资料头部：头像 / 群名 / 分类 / 成员数 / 帖子数 + 三行简介。
class GroupProfileHeader extends StatelessWidget {
  const GroupProfileHeader({
    super.key,
    required this.group,
    required this.isJoined,
    required this.onCollapse,
    required this.onMembersTap,
  });

  final GroupInfo group;
  final bool isJoined;
  final VoidCallback onCollapse;
  final VoidCallback onMembersTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Chimo.image(
                  group.avatar,
                  fallbackAsset: AppAssets.avatarPlace,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  fadeIn: Duration.zero,
                ),
              ),
              12.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: CMText.text(
                            group.name,
                          ).setSpSize(20).setWeight(.w800).setMaxLines(1).setOverflow(.ellipsis),
                        ),
                        6.hGap,
                        GroupLevelBadge(level: group.level),
                      ],
                    ),
                    8.vGap,
                    CmWidget(
                          child: CMText.text(
                            group.type,
                          ).setSpSize(12).setWeight(.w500).setColor(AppColors.gray9A9A9A),
                        )
                        .setPadding(const EdgeInsets.symmetric(horizontal: 10, vertical: 4))
                        .setBackground(AppColors.black2A2A2A)
                        .setRadius(20),
                    10.vGap,
                    Row(
                      children: [
                        CmWidget(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Chimo.image(AppAssets.homePerson, width: 11, height: 11),
                              3.hGap,
                              CMText.text(
                                '${group.memberCount.toInt()}',
                              ).setSpSize(11).setColor(AppColors.gray6E6E6E),
                            ],
                          ),
                        ).setOnTap(onMembersTap),
                        12.hGap,
                        Chimo.image(AppAssets.homeImg, width: 11, height: 11),
                        3.hGap,
                        CMText.text(
                          '${group.picCount.toInt()}',
                        ).setSpSize(11).setColor(AppColors.gray6E6E6E),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          16.vGap,
          // forya chat_group_page：简介始终 maxLines: 3；芯片折叠整个头部。
          CMText.text(group.desc)
              .setSpSize(12)
              .setColor(AppColors.gray9A9A9A)
              .setHeight(1.4)
              .setMaxLines(3)
              .setOverflow(.ellipsis),
          12.vGap,
          Center(
            child: GroupDescToggleChip(expanded: true, joinedStyle: isJoined, onTap: onCollapse),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/models/server_client/group/group.pb.dart';
import '../../../../common/widgets/group_level_badge.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 热门群大卡片：固定高度，视觉风格与设计稿一致。
class PopularGroupCard extends StatelessWidget {
  const PopularGroupCard({
    super.key,
    required this.group,
    this.onJoinTap,
    this.onTap,
    this.onMembersTap,
    this.showJoinAction = true,
  });

  final GroupInfo group;

  /// 右上角 Join / Joined 按钮点击。
  final VoidCallback? onJoinTap;

  /// 整卡点击。
  final VoidCallback? onTap;

  /// 成员数点击（打开成员列表）。
  final VoidCallback? onMembersTap;

  /// 首页 Popular 列表显示加入控件；My Groups 列表隐藏。
  final bool showJoinAction;

  /// 高度足够容纳标题 + 标签 + 两行简介 + 统计。
  static const double cardHeight = 172;
  static const double avatarSize = 72;
  static const double joinIconSize = 32;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      // 整卡可点进详情；避免 Joined 图标区域因无命中子节点变成死区。
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: cardHeight,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          image: Chimo.decorationImage(AppAssets.homeRoomBg, fit: BoxFit.cover),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Chimo.image(
                group.avatar,
                fallbackAsset: AppAssets.avatarPlace,
                width: avatarSize,
                height: avatarSize,
                fit: BoxFit.cover,
                fadeIn: Duration.zero,
              ),
            ),
            12.hGap,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 标题行：名称 + 等级 + 可选加入按钮
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: CMText.text(
                                group.name,
                                style: CMText.darkTitle.copyWith(height: 1.2),
                              ).setMaxLines(1).setOverflow(TextOverflow.ellipsis),
                            ),
                            6.hGap,
                            GroupLevelBadge(level: group.level),
                          ],
                        ),
                      ),
                      if (showJoinAction) ...[
                        4.hGap,
                        // Joined = 灰色仅展示，吞掉点击（不可再点）。Join = 可点的 +。
                        if (group.isJoin)
                          CmWidget(
                            child: _JoinIcon(asset: AppAssets.homeJoined),
                          ).setOpacity(0.9).setOnTap(() {})
                        else
                          CmWidget(child: _JoinIcon(asset: AppAssets.homeJoin)).setOnTap(onJoinTap),
                      ],
                    ],
                  ),
                  6.vGap,
                  // 分类胶囊标签
                  CmWidget(
                        child: CMText.text(group.type)
                            .setSpSize(11)
                            .setWeight(.w500)
                            .setColor(AppColors.gray9A9A9A)
                            .setHeight(1.2),
                      )
                      .setPadding(const EdgeInsets.symmetric(horizontal: 8, vertical: 3))
                      .setBackground(AppColors.black2A2A2A)
                      .setRadius(20),
                  8.vGap,
                  // 简介：固定两行槽位，避免半截裁切。
                  CMText.text(group.desc)
                      .setSpSize(13)
                      .setColor(AppColors.gray9A9A9A)
                      .setHeight(18 / 13)
                      .setMaxLines(2)
                      .setOverflow(.ellipsis),
                  const Spacer(),
                  // 成员数 / 帖子数
                  Row(
                    children: [
                      CmWidget(
                        child: _Stat(
                          iconAsset: AppAssets.homePerson,
                          value: '${group.memberCount.toInt()}',
                        ),
                      ).setOnTap(onMembersTap),
                      14.hGap,
                      _Stat(iconAsset: AppAssets.homeImg, value: '${group.picCount.toInt()}'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JoinIcon extends StatelessWidget {
  const _JoinIcon({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: PopularGroupCard.joinIconSize + 8,
      height: PopularGroupCard.joinIconSize + 8,
      child: Center(
        child: Chimo.image(
          asset,
          width: PopularGroupCard.joinIconSize,
          height: PopularGroupCard.joinIconSize,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// 底部统计行：图标 + 数字。
class _Stat extends StatelessWidget {
  const _Stat({required this.iconAsset, required this.value});

  final String iconAsset;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Chimo.image(iconAsset, width: 12, height: 12),
        4.hGap,
        CMText.text(value).setSpSize(12).setWeight(.w500).setColor(AppColors.gray6E6E6E),
      ],
    );
  }
}

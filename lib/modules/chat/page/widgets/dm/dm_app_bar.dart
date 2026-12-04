import 'package:chimo/common/theme/cm_widget.dart';
import 'package:chimo/common/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/utils/zodiac.dart';
import '../../../model/conversation_model.dart';
import '../../../../profile/page/album_photo_viewer_page.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 私聊导航栏：头像 / 昵称 / 在线点 / 关注 / 更多，下面挂一段可收起的简介。
///
/// [collapse] 是收起进度（0 = 展开，1 = 只剩导航栏那一行），由 View 里的
/// `AnimationController` 驱动 —— 白色消息区顶部那根把手拖的就是它。
class DmAppBar extends StatelessWidget {
  const DmAppBar({
    super.key,
    required this.conversation,
    required this.following,
    required this.collapse,
    required this.onFollowTap,
    required this.onAvatarTap,
    required this.onMoreTap,
    this.loading = false,
    this.isHeartie = false,
  });

  final ConversationModel conversation;
  final bool following;

  /// 0 = 展开，1 = 收起。
  final double collapse;
  final VoidCallback onFollowTap;
  final VoidCallback onAvatarTap;
  final VoidCallback onMoreTap;
  final bool loading;
  final bool isHeartie;

  @override
  Widget build(BuildContext context) {
    final introVisible = 1.0 - collapse;
    final followVisible = introVisible;

    return Padding(
      padding: EdgeInsets.fromLTRB(4, 4, 8, 4 + 8 * introVisible),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 52,
            child: Row(
              children: [
                const AppBackButton(),
                CmWidget(
                  child: ClipOval(
                    child: Chimo.image(
                      conversation.avatarUrl,
                      fallbackAsset: conversation.avatarAsset,
                      width: 36,
                      height: 36,
                      fit: BoxFit.cover,
                      fadeIn: Duration.zero,
                    ),
                  ),
                ).setOnTap(onAvatarTap),
                10.hGap,
                Expanded(
                  child: CmWidget(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Flexible：昵称只占自身宽度，性别紧跟其后；过长再截断。
                            Flexible(
                              child: CMText.text(conversation.title)
                                  .setColor(Colors.white)
                                  .setSpSize(14)
                                  .setWeight(FontWeight.w600)
                                  .setSoftWrap(false)
                                  .setMaxLines(1)
                                  .setOverflow(TextOverflow.ellipsis),
                            ),
                            4.hGap,
                            Chimo.image(
                              conversation.isMale ? AppAssets.genderMan : AppAssets.genderWoman,
                              width: 16,
                              height: 16,
                            ),
                            if (isHeartie) ...[
                              4.hGap,
                              Container(
                                height: 16,
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: AppColors.auctionActorScore,
                                ),
                                child: CMText.text('Heartie').setSpSize(9).setWeight(.w700),
                              ),
                            ],
                          ],
                        ),
                        // 对齐 forya：仅在线时展示在线状态。
                        if (conversation.isOnline) ...[
                          2.vGap,
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.green00F875,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              4.hGap,
                              CMText.text('Online')
                                  .setSpSize(10)
                                  .setWeight(.w400)
                                  .setColor(Colors.white.withValues(alpha: 0.5)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ).setOnTap(onAvatarTap),
                ),
                ClipRect(
                  child: Align(
                    alignment: Alignment.centerRight,
                    widthFactor: followVisible.clamp(0.0, 1.0),
                    child: Opacity(
                      opacity: followVisible.clamp(0.0, 1.0),
                      // forya：未关注时才显示关注；关注后隐藏。
                      child: following
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: onFollowTap,
                                child: Container(
                                  width: 64,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.primaryGradient,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: CMText.text(
                                    'Follow',
                                  ).setSpSize(12).setWeight(.w600).setColor(AppColors.black1C1C1E),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
                CmWidget(
                  child: Chimo.image(
                    AppAssets.chatDmMore,
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                  ),
                ).setPadding(const EdgeInsets.all(8)).setOnTap(onMoreTap),
              ],
            ),
          ),
          ClipRect(
            child: Align(
              alignment: Alignment.topLeft,
              heightFactor: introVisible.clamp(0.0, 1.0),
              child: Opacity(
                opacity: introVisible.clamp(0.0, 1.0),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CMText.text(
                        conversation.signatureDisplay,
                      ).setSpSize(12).setWeight(.w400).setMaxLines(1).setOverflow(.ellipsis),
                      8.vGap,
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (Zodiac.chipLabel(conversation.zodiac).isNotEmpty)
                            _ProfileTag(label: Zodiac.chipLabel(conversation.zodiac)),
                          if (conversation.heightInches > 0)
                            _ProfileTag(
                              label: '${conversation.heightInches} Inch',
                              iconAsset: AppAssets.tagHeight,
                            ),
                          if (conversation.weightLb > 0)
                            _ProfileTag(
                              label: '${conversation.weightLb} LB',
                              iconAsset: AppAssets.tagWeight,
                            ),
                        ],
                      ),
                      if (loading) ...[
                        10.vGap,
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54),
                        ),
                      ],
                      if (conversation.momentUrls.isNotEmpty) ...[
                        12.vGap,
                        SizedBox(
                          height: 72,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: conversation.momentUrls.length,
                            separatorBuilder: (_, _) => 6.hGap,
                            itemBuilder: (context, i) {
                              return CmWidget(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Chimo.image(
                                    conversation.momentUrls[i],
                                    fallbackAsset: AppAssets.avatarPlace,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                    fadeIn: Duration.zero,
                                  ),
                                ),
                              ).setOnTap(
                                () => AlbumPhotoViewerPage.open(
                                  context,
                                  paths: conversation.momentUrls,
                                  initialIndex: i,
                                ),
                              );
                            },
                          ),
                        ),
                      ] else if (conversation.momentAssets.isNotEmpty) ...[
                        12.vGap,
                        SizedBox(
                          height: 72,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: conversation.momentAssets.length,
                            separatorBuilder: (_, _) => 6.hGap,
                            itemBuilder: (context, i) {
                              return CmWidget(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Chimo.image(
                                    conversation.momentAssets[i],
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ).setOnTap(
                                () => AlbumPhotoViewerPage.open(
                                  context,
                                  paths: conversation.momentAssets,
                                  initialIndex: i,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTag extends StatelessWidget {
  const _ProfileTag({required this.label, this.iconAsset});

  final String label;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    // 不要设置 Container.alignment — 在 Wrap 内会撑满最大宽度。
    return CmWidget(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (iconAsset != null) ...[Chimo.image(iconAsset!, width: 14, height: 14), 3.hGap],
              CMText.text(label).setSpSize(12).setWeight(.w400),
            ],
          ),
        )
        .setSize(height: 22)
        .setPadding(const EdgeInsets.symmetric(horizontal: 10))
        .setBackground(Colors.white.withValues(alpha: 0.12))
        .setRadius(4);
  }
}

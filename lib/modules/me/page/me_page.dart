import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/me_logic.dart';
import '../model/me_menu_data.dart';
import 'widgets/me_action_cards.dart';
import 'widgets/me_features_drawer.dart';
import 'widgets/me_profile_header.dart';

/// Me 页：`mine_bg` 背景与屏幕宽度一致。
class MePage extends GetView<MeLogic> {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black111111,
      backdrop: Chimo.image(AppAssets.mineBg, fit: BoxFit.fitWidth, alignment: Alignment.topCenter),
      appBar: _toolbar(),
      body: AppPullRefresh(
        onRefresh: controller.load,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                30.vGap,
                Obx(
                  () => MeProfileHeader(
                    profile: controller.profile.value,
                    onAvatarTap: () => controller.openPersonalProfile(),
                    onProfileTap: () => controller.openPersonalProfile(),
                  ),
                ),
                18.vGap,
                Obx(
                  () => _StatsRow(
                    stats: controller.stats,
                    onStatTap: (item) => controller.openStat(item),
                  ),
                ),
                16.vGap,
                Obx(
                  () => MeActionCards(
                    coinText: controller.coinText.value,
                    wealthText: controller.wealthText,
                    peerageText: controller.peerageText,
                    onWalletTap: () => controller.onQuickAccess('wallet'),
                    onLevelTap: () => controller.onQuickAccess('level'),
                    onPeerageTap: () => controller.onQuickAccess('peerage'),
                  ),
                ),
                20.vGap,
                _FeaturedGames(
                  items: MeMenuData.featuredGames,
                  onItemTap: (item) => controller.onQuickAccess(item.id),
                ),
                16.vGap,
                Obx(() {
                  if (controller.inviteUrl.isEmpty) return const SizedBox.shrink();
                  return CmWidget(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Chimo.image(
                        AppAssets.mineInviteEarn,
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ).setOnTap(() => controller.onQuickAccess('invite'));
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbar() {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _actionButton(AppAssets.mineMenu, _openMenu),
              const Spacer(),
              _actionButton(AppAssets.mineEdit, () => controller.openEditProfile()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(String asset, VoidCallback onTap) {
    return CmWidget(
          child: Chimo.image(asset, width: 14.w, fit: BoxFit.fitWidth),
        )
        .setSize(width: 28.w, height: 28.w)
        .setAlignment(Alignment.center)
        .setBackground(AppColors.black20)
        .setRadius(14)
        .setOnTap(onTap);
  }

  Future<void> _openMenu() {
    return MeFeaturesDrawer.show(
      onItemTap: (item) {
        Get.back();
        controller.onQuickAccess(item.id);
      },
    );
  }
}

/// 社交数据：数字在上、标签在下，未读红点贴在数字右上。
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats, this.onStatTap});

  final List<MeStatItem> stats;
  final ValueChanged<MeStatItem>? onStatTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final item in stats) _StatItem(item: item, onTap: () => onStatTap?.call(item)),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.item, this.onTap});

  final MeStatItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badge = item.badge;
    return Expanded(
      child: CmWidget(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                CMText.text(item.value).setSpSize(18).setWeight(.w800).setHeight(1.1),
                if (badge > 0)
                  Positioned(
                    top: -8,
                    right: -10,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.rgba(253, 75, 75, 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: CMText.text(
                        badge > 99 ? '99+' : '$badge',
                      ).setSpSize(9).setWeight(.w700).setHeight(1),
                    ),
                  ),
              ],
            ),
            4.vGap,
            CMText.text(item.label)
                .setSpSize(12)
                .setWeight(.w400)
                .setColor(AppColors.gray9A9A9A)
                .setHeight(1.1)
                .setMaxLines(1)
                .setOverflow(.ellipsis),
          ],
        ),
      ).setOnTap(onTap),
    );
  }
}

/// Featured Games：四列，切图铺底，文案贴在底部。
class _FeaturedGames extends StatelessWidget {
  const _FeaturedGames({required this.items, this.onItemTap});

  final List<QuickAccessItem> items;
  final ValueChanged<QuickAccessItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CMText.text('Featured Games').setSpSize(16).setWeight(.w800).setHeight(1.2),
        12.vGap,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8.w,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return _FeaturedGameTile(
              item: item,
              onTap: onItemTap == null ? null : () => onItemTap!(item),
            );
          },
        ),
      ],
    );
  }
}

class _FeaturedGameTile extends StatelessWidget {
  const _FeaturedGameTile({required this.item, this.onTap});

  final QuickAccessItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Chimo.image(item.iconAsset, fit: BoxFit.cover),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(2.w, 0, 2.w, 6.w),
              child: CMText.text(item.label)
                  .setSpSize(11)
                  .setWeight(.w500)
                  .setColor(AppColors.white70)
                  .setHeight(1.1)
                  .setMaxLines(1)
                  .setTextAlign(.center)
                  .setOverflow(.ellipsis),
            ),
          ),
        ],
      ),
    ).setRadius(16.r).setOnTap(onTap);
  }
}

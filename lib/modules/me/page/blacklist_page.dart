import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/blacklist_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 黑名单。 [BlacklistLogic] 由路由 binding 注入。
class BlacklistPage extends GetView<BlacklistLogic> {
  const BlacklistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppNavBar(title: 'Blacklist'),
      body: Obx(_buildList),
    );
  }

  Widget _buildList() {
    final users = controller.users.toList();
    final loading = controller.loading.value;

    final Widget sliver;
    if (users.isEmpty && !loading) {
      sliver = const AppEmptyHolder.empty(
        message: 'No blocked users',
        icon: AppAssets.friendsEmpty,
      ).asSliver;
    } else {
      sliver = SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        sliver: SliverList.separated(
          itemCount: users.length,
          separatorBuilder: (_, _) => 8.vGap,
          itemBuilder: (context, index) {
            final user = users[index];
            return _BlacklistTile(
              nickname: user.nickname,
              avatar: user.avatar,
              onUnblock: () => controller.unblock(user.id.toString()),
            );
          },
        ),
      );
    }
    return AppPullRefresh(onRefresh: controller.load, slivers: [sliver]);
  }
}

class _BlacklistTile extends StatelessWidget {
  const _BlacklistTile({required this.nickname, required this.avatar, required this.onUnblock});

  final String nickname;
  final String avatar;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.black2A2A2A,
                backgroundImage: AppImage.providerOf(avatar),
                child: avatar.isEmpty
                    ? const Icon(Icons.person, color: AppColors.gray9A9A9A)
                    : null,
              ),
              12.hGap,
              Expanded(child: CMText.text(nickname).setSpSize(15).setWeight(.w600)),
              CmButton(
                CMText.text('Unblock').setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
                padding: const EdgeInsets.all(12),
                onTap: onUnblock,
              ),
            ],
          ),
        )
        .setPadding(const EdgeInsets.symmetric(horizontal: 14, vertical: 12))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(14);
  }
}

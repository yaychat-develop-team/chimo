import 'package:chimo/common/extensions/cm_mix.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_input.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/widgets/gender_age_chip.dart';
import '../logic/friends_logic.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/base.pbenum.dart';
import '../../../common/models/server_client/user.pb.dart';
import 'package:chimo/common/widgets/app_image.dart';

/// 通讯录：好友（互关）/ 关注（我关注的）/ 粉丝（关注我的）。
class FriendsPage extends GetView<FriendsLogic> {
  const FriendsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AppScaffold(
        appBar: _FriendsHeader(
          current: controller.tabIndex.value,
          onBack: AppJumper.back,
          onTabChanged: controller.selectTab,
        ),
        body: AppPullRefresh(
          onRefresh: controller.load,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          header: _FriendsSearchField(
            controller: controller.input,
            hintText: FriendsLogic.tabs[controller.tabIndex.value].searchHint,
          ),
          slivers: [
            if (controller.error.value != null && controller.users.isEmpty)
              AppEmptyHolder.error(
                message: controller.error.value!,
                onRetry: () => controller.load(),
              ).asSliver
            else if (controller.users.isEmpty && !controller.loading.value)
              AppEmptyHolder.empty(
                message: FriendsLogic.tabs[controller.tabIndex.value].emptyTitle,
                icon: AppAssets.friendsEmpty,
              ).asSliver
            else
              SliverList.separated(
                itemCount: controller.users.length,
                separatorBuilder: (_, _) => 10.vGap,
                itemBuilder: (context, index) {
                  return _FriendTile(
                    user: controller.users[index],
                    onTap: () => controller.openProfile(controller.users[index]),
                    onChat: () => controller.openChat(controller.users[index]),
                    onFollow: controller.users[index].relationType == RelationType.FAN
                        ? () => controller.follow(controller.users[index])
                        : null,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _FriendsHeader extends StatelessWidget {
  const _FriendsHeader({required this.current, required this.onBack, required this.onTabChanged});

  final int current;
  final VoidCallback onBack;
  final ValueChanged<int> onTabChanged;

  static const _accent = AppColors.green29EEAA;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.gray333333, width: 0.5)),
        ),
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              AppBackButton(onBack: onBack),
              Expanded(
                child: Row(
                  children: FriendsLogic.tabs.indexed.map((entry) {
                    final (index, tab) = entry;
                    return Expanded(
                      child: _FriendsTabLabel(
                        label: tab.label,
                        selected: current == index,
                        accent: _accent,
                        onTap: () => onTabChanged(index),
                      ),
                    );
                  }).toList(),
                ),
              ),
              48.hGap,
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendsTabLabel extends StatelessWidget {
  const _FriendsTabLabel({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Center(
        child: IntrinsicWidth(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CMText.text(label)
                  .setSpSize(16)
                  .setWeight(selected ? FontWeight.w700 : FontWeight.w500)
                  .setColor(selected ? accent : AppColors.gray9A9A9A)
                  .setTextAlign(.center),
              8.vGap,
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                height: 3,
                decoration: BoxDecoration(
                  color: selected ? accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    ).setPadding(const EdgeInsets.only(top: 10)).setOnTap(onTap);
  }
}

class _FriendsSearchField extends StatelessWidget {
  const _FriendsSearchField({required this.controller, required this.hintText});

  final TextEditingController controller;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            children: [
              Chimo.image(
                AppAssets.msgSearch,
                width: 18,
                height: 18,
                color: AppColors.white,
                fit: BoxFit.contain,
              ),
              10.hGap,
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: AppColors.white, fontSize: 15),
                  cursorColor: AppColors.green1BBA77,
                  decoration: AppInputDecoration(
                    isDense: true,
                    hintText: hintText,
                    hintStyle: const TextStyle(color: AppColors.white36, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        )
        .setSize(height: 44)
        .setMargin(EdgeInsets.symmetric(vertical: 12, horizontal: 8.w))
        .setPadding(const EdgeInsets.symmetric(horizontal: 14))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(22);
  }
}

class _FriendTile extends StatelessWidget {
  const _FriendTile({required this.user, required this.onTap, required this.onChat, this.onFollow});

  final User user;
  final VoidCallback onTap;
  final VoidCallback onChat;
  final VoidCallback? onFollow;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            children: [
              AppImage.avatar(user.avatar, fallbackAsset: AppAssets.avatarPlace, size: 52),
              12.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: CMText.text(
                            user.nickname,
                            style: CMText.darkTitle,
                          ).setMaxLines(1).setOverflow(TextOverflow.ellipsis),
                        ),
                        8.hGap,
                        if (user.genderKnown) GenderAgeChip(isMale: user.male, age: user.age),
                      ],
                    ),
                    6.vGap,
                    CMText.text(
                      'ID:${user.uid}',
                    ).setSpSize(13).setWeight(.w400).setColor(AppColors.gray9A9A9A),
                  ],
                ),
              ),
              10.hGap,
              if (onFollow != null)
                _ActionChip(label: 'Follow', filled: true, onTap: onFollow)
              else
                _ActionChip(label: 'Chat', filled: false, onTap: onChat),
            ],
          ),
        )
        .setPadding(EdgeInsets.symmetric(vertical: 10.w, horizontal: 8.w))
        .setBackground(AppColors.white8)
        .setRadius(12)
        .setOnTap(onTap);
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.label, required this.filled, required this.onTap});

  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: CMText.text(label)
              .setSpSize(14)
              .setWeight(filled ? FontWeight.w800 : FontWeight.w700)
              .setColor(filled ? Colors.black : AppColors.green1CFF8A),
        )
        .setSize(height: 32)
        .setPadding(const EdgeInsets.symmetric(horizontal: 16))
        .setAlignment(Alignment.center)
        .setBackground(filled ? AppColors.green1CFF8A : AppColors.green1A3A28)
        .setRadius(16)
        .setOnTap(onTap);
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/app_jumper.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/rtc.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/chimo.dart';
import '../logic/heart_link_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Host Outlookers：进房用户气泡浮层。对齐产品脑图「Outlookers」+ joyride `HtRoomUserList`。
abstract final class HeartLinkOutlookers {
  static Future<void> show() async {
    if (!Get.isRegistered<HeartLinkLogic>()) return;
    final ht = Get.find<HeartLinkLogic>();
    if (!ht.isHost) return;
    await ht.refreshUserList();
    await Get.bottomSheet(
      const _OutlookersBody(),
      isScrollControlled: true,
      backgroundColor: AppColors.black1C1C1E,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    );
  }
}

class _OutlookersBody extends StatelessWidget {
  const _OutlookersBody();

  @override
  Widget build(BuildContext context) {
    final ht = Get.find<HeartLinkLogic>();
    final height = MediaQuery.sizeOf(context).height * 0.55;
    return SizedBox(
      height: height,
      child: Obx(() {
        final users = ht.outlookerUsers;
        return Column(
          children: [
            10.vGap,
            CmWidget().setSize(width: 36, height: 4).setBackground(AppColors.white20).setRadius(2),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(children: [CMText.text('Outlookers').setSpSize(16).setWeight(.w700)]),
            ),
            Expanded(
              child: users.isEmpty
                  ? Center(
                      child: CMText.text('No guests yet').setSpSize(13).setColor(AppColors.white50),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        return _Bubble(
                          user: users[index],
                          number: index + 1,
                          onTap: () async {
                            final u = users[index];
                            final uid = u.id.toInt();
                            ht.dismissOutlooker(uid);
                            Get.back();
                            await AppJumper.showUserProfileSheet(
                              uid: '$uid',
                              name: u.nickname,
                              avatar: u.avatar,
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.user, required this.number, required this.onTap});

  final SimpleChannelUser user;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.pinkFC5CC6, width: 1.5),
                ),
                child: ClipOval(
                  child: Chimo.image(
                    user.avatar,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    fallbackAsset: AppAssets.avatarPlace,
                  ),
                ),
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: AppColors.redFD4B4B,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: CMText.text('$number').setSpSize(10).setWeight(.w700).setHeight(1),
                ),
              ),
            ],
          ),
          6.vGap,
          CMText.text(user.nickname)
              .setSpSize(11)
              .setColor(AppColors.white70)
              .setMaxLines(1)
              .setTextAlign(.center)
              .setOverflow(.ellipsis),
        ],
      ),
    );
  }
}

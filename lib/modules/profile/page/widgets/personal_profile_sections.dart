import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/extensions/cm_relation.dart';
import '../../../../common/models/server_client/gift_wall.pb.dart';
import '../../../../common/models/server_client/user_realtion.pb.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_button.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 资料页神秘卡入口。对齐 joyride `_revealCardWidget` + 设计图。
class ProfileRevealCardBanner extends StatelessWidget {
  const ProfileRevealCardBanner({super.key, required this.isMale, required this.onReveal});

  final bool isMale;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final who = isMale ? 'His' : 'Her';
    final whom = isMale ? 'him' : 'her';
    return Padding(
      padding: EdgeInsets.only(top: 8.w, right: 16.w, bottom: 8.w),
      child: GestureDetector(
        onTap: onReveal,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 60.w,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 12.w,
                child: Container(
                  height: 48.w,
                  decoration: BoxDecoration(
                    gradient: AppColors.revealCardBanner,
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Row(
                    children: [
                      84.hGap,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CMText.text(
                              '$who Reveal Card',
                            ).setSpSize(13).setWeight(.w600).setHeight(1.2),
                            CMText.text('Your match value with $whom is 99%')
                                .setSpSize(10)
                                .setWeight(.w400)
                                .setColor(AppColors.white70)
                                .setHeight(1.2),
                          ],
                        ),
                      ),
                      Container(
                        width: 59.w,
                        height: 22.w,
                        alignment: Alignment.center,
                        decoration: const ShapeDecoration(
                          shape: StadiumBorder(),
                          color: AppColors.white,
                        ),
                        child: CMText.text(
                          'Reveal',
                        ).setSpSize(12).setWeight(.w500).setColor(AppColors.pinkFF42D9),
                      ),
                      9.hGap,
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                child: Chimo.image(AppAssets.revealCardItem, height: 60.w, fit: BoxFit.fitHeight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 在房条：贴头像右侧重叠展示。自己 / 他人主页都显示。
class ProfilePartyBanner extends StatelessWidget {
  const ProfilePartyBanner({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmButton(
          Row(
            children: [
              36.hGap,
              Chimo.image(
                AppAssets.roomFloatWave,
                width: 12.w,
                fit: BoxFit.fitWidth,
                color: AppColors.green00F875,
                colorBlendMode: BlendMode.srcIn,
              ),
              6.hGap,
              Expanded(
                child: CMText.text(title.isEmpty ? 'In Party' : 'In Party: $title')
                    .setSpSize(12)
                    .setWeight(.w500)
                    .setColor(AppColors.green00F875)
                    .setHeight(1.2)
                    .setMaxLines(1)
                    .setOverflow(.ellipsis),
              ),
              8.hGap,
              Container(
                height: 14.w,
                width: 14.w,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.green00F875,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_forward_ios, size: 10.w, color: Colors.black),
              ),
            ],
          ),
        )
        .setHeight(30)
        .setMargin(const EdgeInsets.only(right: 16))
        .setPadding(const EdgeInsets.symmetric(horizontal: 12))
        .setGradient(
          LinearGradient(
            colors: [AppColors.rgba(0, 254, 168, 0.2), AppColors.rgba(0, 248, 117, 0.2)],
          ),
        )
        .setRadius(18)
        .setBorder(Border.all(color: AppColors.rgba(0, 248, 117, 0.5), width: 0.5))
        .setOnTap(onTap);
  }
}

/// 资料页 Relationship 入口。对齐 joyride 改版后的 `RelationEntranceWidget`。
class ProfileRelationshipSection extends StatelessWidget {
  const ProfileRelationshipSection({super.key, required this.relations, this.onTap});

  final List<Relation> relations;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16, bottom: 8),
            child: CmWidget(
              child: Row(
                children: [
                  CMText.text('Relationship').setSpSize(14).setWeight(.w600).setHeight(21 / 14),
                  const Spacer(),
                  CMText.text(
                    '${relations.length}',
                  ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray9A9A9A),
                  4.hGap,
                  Chimo.image(
                    AppAssets.roomArrowRight,
                    width: 6,
                    height: 12,
                    color: AppColors.gray9A9A9A,
                  ),
                ],
              ),
            ).setOnTap(onTap),
          ),
          CmWidget(
            child: relations.isEmpty
                ? Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Chimo.image(AppAssets.relationHolder, width: 96, fit: BoxFit.fitWidth),
                  )
                : SizedBox(
                    height: 115.w,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(right: 16),
                      itemCount: relations.length,
                      separatorBuilder: (_, _) => 8.hGap,
                      itemBuilder: (context, index) => _RelationEntranceCard(relations[index]),
                    ),
                  ),
          ).setOnTap(onTap),
        ],
      ),
    );
  }
}

class _RelationEntranceCard extends StatelessWidget {
  const _RelationEntranceCard(this.relation);

  final Relation relation;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 33.w),
          child: Chimo.image(relation.smallBgAsset, width: 96, height: 82, fit: BoxFit.fill),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            AppImage.avatar(relation.toUser.avatar, size: 60.w),
            Chimo.image(relation.iconAsset, width: 78, fit: BoxFit.fitWidth),
          ],
        ),
        if (!relation.isHearties)
          Positioned(
            top: 80.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 1.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.w),
                gradient: LinearGradient(colors: relation.gradientColors),
              ),
              child: CMText.text('Lv.${relation.level}').setSpSize(12).setWeight(.w700),
            ),
          ),
      ],
    );
  }
}

/// 设计图 Gift Wall 横条。对齐资料卡 `_GiftWallCard`。
class ProfileGiftWallBanner extends StatelessWidget {
  const ProfileGiftWallBanner({super.key, required this.wall, required this.onTap});

  final GiftWallListRsp wall;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final level = wall.hasLevelInfo() ? wall.levelInfo : null;
    final unlocked = level?.receiveGift.toInt() ?? 0;
    final total = level?.totalGift.toInt() ?? 0;
    final icons = wall.itemList
        .map((item) => item.icon.trim())
        .where((icon) => icon.isNotEmpty)
        .take(4)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(top: 20, right: 16),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 64,
          padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [AppColors.purpleA510FF, AppColors.blue0056FF],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text('Gift Wall').setSpSize(15).setWeight(.w800).setHeight(1.2),
                    2.vGap,
                    CMText.text('Unlocked: $unlocked/$total')
                        .setSpSize(12)
                        .setWeight(.w500)
                        .setColor(AppColors.white.withValues(alpha: 0.85))
                        .setHeight(1.2),
                  ],
                ),
              ),
              if (icons.isNotEmpty) ...[
                ...List.generate(icons.length, (i) {
                  return Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                    child:
                        CmWidget(
                              child: Chimo.image(
                                icons[i],
                                width: 32,
                                height: 32,
                                fit: BoxFit.contain,
                              ),
                            )
                            .setSize(width: 40, height: 40)
                            .setPadding(const EdgeInsets.all(4))
                            .setBackground(AppColors.black30)
                            .setRadius(10),
                  );
                }),
                6.hGap,
              ],
              Chimo.image(AppAssets.roomArrowRight, width: 6, height: 12, color: AppColors.white),
            ],
          ),
        ),
      ),
    );
  }
}

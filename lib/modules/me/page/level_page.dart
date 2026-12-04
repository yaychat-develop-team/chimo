import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/level_logic.dart';
import 'package:chimo/common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 我的等级 — 对齐 forya `MineLevelPage` / `MineLevelModel`。
class LevelPage extends StatefulWidget {
  const LevelPage({
    super.key,
    this.level = 0,
    this.experience = 0,
    this.moreExpForNextLevel = 0,
    this.totalExperience = 0,
  });

  /// 四个初始值只作首帧预填（深链没带参数也能进来），
  /// [LevelLogic.onReady] 会再拉一次盖掉。
  final int level;
  final int experience;
  final int moreExpForNextLevel;
  final int totalExperience;

  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage> {
  late final LevelLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(
      LevelLogic(
        initialLevel: widget.level,
        initialExperience: widget.experience,
        initialMoreExpForNextLevel: widget.moreExpForNextLevel,
        initialTotalExperience: widget.totalExperience,
      ),
    );
  }

  @override
  void dispose() {
    if (Get.isRegistered<LevelLogic>()) Get.delete<LevelLogic>();
    super.dispose();
  }

  static const _mainColors = [
    AppColors.gray4E566B,
    AppColors.blue1587F2,
    AppColors.purple6A39F5,
    AppColors.orangeE97B15,
    AppColors.redE7425F,
    AppColors.redAE1817,
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(
        title: 'My Level',
        titleStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
        trailing: CmButton(
          const Icon(Icons.help_outline, color: Colors.white, size: 24),
          width: 48,
          height: 48,
          onTap: AppJumper.toLevelsHelp,
        ),
      ),
      backgroundColor: AppColors.purple0C052A,
      backdrop: Chimo.image(
        AppAssets.levelBg,
        width: MediaQuery.sizeOf(context).width,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
      ),
      body: AppPullRefresh(
        onRefresh: logic.load,
        accentColor: AppColors.yellowFFD54F,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 卡片这一块跟着 profile 重建；下面的特权卡是常量，别一起包。
                Obx(() {
                  final profile = logic.profile.value;
                  final mainColor = _mainColors[logic.levelIndex];
                  return _CurrentLevelCard(
                    level: profile.vipLevel,
                    levelIndex: logic.levelIndex,
                    mainColor: mainColor,
                    progressColors: [mainColor.withValues(alpha: 0.5), mainColor],
                    experienceText: logic.experienceText,
                    levelUpText: logic.levelUpText,
                    percent: logic.percent,
                  );
                }),
                24.vGap,
                const _SectionTitle(),
                16.vGap,
                const _PrivilegeCard(
                  iconAsset: AppAssets.levelPrivilegeBadge,
                  title: 'Level Badge',
                  activationLabel: 'Activation Level: 1',
                  description:
                      'Your personal homepage display your level badges. The higher your level is, the more splendid the badge becomes.',
                ),
                12.vGap,
                const _PrivilegeCard(
                  iconAsset: AppAssets.levelPrivilegeAssist,
                  title: 'Exclusive Assistance',
                  activationLabel: 'Activation Level: 1',
                  description:
                      'Own exclusive assistance, 1-on-1 problem-solving, priority registration for activities.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentLevelCard extends StatelessWidget {
  const _CurrentLevelCard({
    required this.level,
    required this.levelIndex,
    required this.mainColor,
    required this.progressColors,
    required this.experienceText,
    required this.levelUpText,
    required this.percent,
  });

  final int level;
  final int levelIndex;
  final Color mainColor;
  final List<Color> progressColors;
  final String experienceText;
  final String levelUpText;
  final double percent;

  static const double _startMargin = 17;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 19),
          child: Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              image: AppImage.decorationImage(AppAssets.levelCardBg(levelIndex), fit: BoxFit.fill),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
                  decoration: BoxDecoration(
                    color: mainColor.withValues(alpha: 0.2),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: CMText.text(
                    'Current level',
                  ).setSpSize(10).setWeight(.w500).setColor(mainColor),
                ),
                4.vGap,
                Padding(
                  padding: const EdgeInsets.only(left: _startMargin, top: 6),
                  child: CMText.text('Lv.$level')
                      .setSpSize(36)
                      .setWeight(.w800)
                      .setColor(mainColor)
                      .setHeight(1)
                      .setFontStyle(.italic),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(left: _startMargin),
                  child: CMText.text(
                    experienceText,
                  ).setSpSize(11).setWeight(.w400).setColor(mainColor),
                ),
                CmWidget(
                      child: FractionallySizedBox(
                        widthFactor: percent.clamp(0.0, 1.0),
                        heightFactor: 1,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: LinearGradient(colors: progressColors),
                          ),
                        ),
                      ),
                    )
                    .setMargin(
                      const EdgeInsets.only(left: _startMargin, top: 6, right: _startMargin),
                    )
                    .setSize(height: 4)
                    .setBackground(Colors.white)
                    .setRadius(2),
                if (levelUpText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: _startMargin, top: 6),
                    child: CMText.text(
                      levelUpText,
                    ).setSpSize(11).setWeight(.w400).setColor(mainColor),
                  ),
                20.vGap,
              ],
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: Chimo.image(
            AppAssets.levelBadgeHero(levelIndex),
            width: 142,
            height: 124,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          Chimo.image(AppAssets.levelPrivilegeAccent, width: 39, height: 15, fit: BoxFit.contain),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: CMText.text('Level Privilege').setSpSize(18).setWeight(.w600),
          ),
        ],
      ),
    );
  }
}

class _PrivilegeCard extends StatelessWidget {
  const _PrivilegeCard({
    required this.iconAsset,
    required this.title,
    required this.activationLabel,
    required this.description,
  });

  final String iconAsset;
  final String title;
  final String activationLabel;
  final String description;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Chimo.image(iconAsset, width: 92, height: 92, fit: BoxFit.contain),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    Container(
                      width: 100,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.purple504970,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                        ),
                      ),
                      child: CMText.text(activationLabel).setSpSize(9).setWeight(.w400),
                    ),
                  ],
                ),
                2.vGap,
                CMText.text(title).setSpSize(14).setWeight(.w700),
                4.vGap,
                CMText.text(description)
                    .setSpSize(11)
                    .setWeight(.w400)
                    .setColor(Colors.white.withValues(alpha: 0.8))
                    .setHeight(1.35),
                18.vGap,
              ],
            ),
          ),
        ],
      ),
    ).setBackground(AppColors.purple272048).setRadius(12);
  }
}

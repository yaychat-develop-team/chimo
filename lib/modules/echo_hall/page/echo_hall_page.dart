import 'package:chimo/common/extensions/cm_mix.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/auction.pb.dart';
import '../../../common/models/server_client/base.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/text_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/echo_hall_logic.dart';
import '../../../common/widgets/app_loading.dart';

/// EchoHall。UI 对齐设计稿；逻辑对齐 joyride `EchoHallPage`。
class EchoHallPage extends StatefulWidget {
  const EchoHallPage({super.key, int? targetUid}) : targetUid = targetUid ?? 0;

  final int targetUid;

  @override
  State<EchoHallPage> createState() => _EchoHallPageState();
}

class _EchoHallPageState extends State<EchoHallPage> {
  late final int _uid;
  late final EchoHallLogic logic;

  @override
  void initState() {
    super.initState();
    _uid = widget.targetUid > 0 ? widget.targetUid : SessionInfo.uid;
    logic = EchoHallLogic.put(_uid);
  }

  @override
  void dispose() {
    EchoHallLogic.delete(_uid);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backdrop: AppImage.image(
        AppAssets.homeTopBg,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
      appBar: AppNavBar(
        title: 'EchoHall',
        trailing: logic.isMine
            ? CmWidget(
                child: CMText.text(
                  'My Agent',
                ).setSpSize(14).setWeight(.w500).setColor(AppColors.white70),
              ).setPadding(EdgeInsets.only(right: 16.w)).setOnTap(AppJumper.toMyAgent)
            : null,
      ),
      body: Obx(() {
        if (logic.loading.value && logic.info.value == null) {
          return const AppLoading();
        }
        return AppPullRefresh(
          onRefresh: logic.load,
          padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 16.w),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeaderCard(logic: logic),
                  20.vGap,
                  _SectionTitle(logic: logic),
                  12.vGap,
                ],
              ),
            ),
            _TalentSliver(logic: logic),
          ],
        );
      }),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.logic});

  final EchoHallLogic logic;

  @override
  Widget build(BuildContext context) {
    final signed = logic.signed;
    final user = signed?.user;
    final hasAgent = logic.hasAgent;
    // 自己视角始终展示到期；他人无 Holder 时展示占位文案。
    final showExpire = logic.isMine || !hasAgent;
    final expireText = hasAgent
        ? 'Contract expires in ${signed?.expiryDate ?? 0} days'
        : "Who's the Lucky Holder?";

    return SizedBox(
      width: double.infinity,
      height: 108.w,
      child: Stack(
        children: [
          Positioned.fill(child: Chimo.image(AppAssets.echoHallHeaderCard, fit: BoxFit.fill)),
          Padding(
            padding: EdgeInsets.only(left: 16.w, right: 20.w, top: 16.w, bottom: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _Avatar(url: user?.avatar, size: 54.w, borderColor: AppColors.white50),
                          10.hGap,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _NameWithGender(user: user, fontSize: 16),
                                4.vGap,
                                _CoinValueRow(
                                  label: 'Talent Value:',
                                  value: TextFmt.toCommaValue(signed?.value),
                                  valueColor: AppColors.yellowFDE42B,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (showExpire) ...[
                        const Spacer(),
                        Row(
                          children: [
                            if (hasAgent) ...[
                              Chimo.image(AppAssets.auctionClock, width: 12, height: 12),
                              4.hGap,
                            ],
                            Expanded(
                              child: CMText.text(expireText)
                                  .setSpSize(12)
                                  .setWeight(.w400)
                                  .setColor(AppColors.white70)
                                  .setMaxLines(1)
                                  .setOverflow(.ellipsis),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                10.hGap,
                _HolderBlock(hasAgent: hasAgent, agent: hasAgent ? signed?.agent : null),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HolderBlock extends StatelessWidget {
  const _HolderBlock({required this.hasAgent, this.agent});

  final bool hasAgent;
  final CommonUser? agent;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 90.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 4.w),
                child: hasAgent
                    ? _Avatar(url: agent?.avatar, size: 42.w, borderColor: AppColors.white50)
                    : Chimo.image(AppAssets.roomSeatEmpty, width: 42, height: 42),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                decoration: const ShapeDecoration(
                  shape: StadiumBorder(),
                  gradient: LinearGradient(
                    colors: [AppColors.yellowFCDA42, AppColors.orangeFFAD02],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: CMText.text(
                  'My Holder',
                ).setSpSize(10).setWeight(.w500).setColor(AppColors.black),
              ),
            ],
          ),
          2.vGap,
          CMText.text(hasAgent ? (agent?.nickname ?? '') : 'No Holder Yet')
              .setColor(hasAgent ? AppColors.white : AppColors.white50)
              .setSpSize(hasAgent ? 12 : 10)
              .setWeight(FontWeight.w400)
              .setMaxLines(1)
              .setOverflow(TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.logic});

  final EchoHallLogic logic;

  @override
  Widget build(BuildContext context) {
    final prefix = logic.isMine ? 'My' : 'His';
    return Row(
      children: [
        CMText.text('$prefix Talent').setSpSize(16).setWeight(.w700),
        6.hGap,
        CMText.text(
          '· ${logic.artists.length}',
        ).setSpSize(16).setWeight(.w500).setColor(AppColors.gray9A9A9A),
        const Spacer(),
        if (!logic.isMine) ...[
          CMText.text('Team Value:').setSpSize(12).setWeight(.w400).setColor(AppColors.gray9A9A9A),
          2.hGap,
          Chimo.image(AppAssets.auctionCoin, width: 12, height: 12),
          2.hGap,
          CMText.text(
            TextFmt.toCommaValue(logic.teamValue),
          ).setSpSize(12).setWeight(.w700).setColor(AppColors.yellowFDE42B),
        ],
      ],
    );
  }
}

class _TalentSliver extends StatelessWidget {
  const _TalentSliver({required this.logic});

  final EchoHallLogic logic;

  @override
  Widget build(BuildContext context) {
    final artists = logic.artists;
    if (artists.isEmpty) {
      return const AppEmptyHolder.empty(
        message: 'No talent yet',
        icon: AppAssets.friendsEmpty,
      ).asSliver;
    }
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: logic.isMine ? 1 : 3,
        childAspectRatio: logic.isMine ? 343 / 135 : 108 / 160,
        mainAxisSpacing: 12.w,
        crossAxisSpacing: 9.w,
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final artist = artists[index];
        return logic.isMine
            ? _MineTalentCard(artist: artist, onRenew: () => logic.renew(artist))
            : _OtherTalentCard(artist: artist);
      }, childCount: artists.length),
    );
  }
}

class _MineTalentCard extends StatelessWidget {
  const _MineTalentCard({required this.artist, required this.onRenew});

  final Artist artist;
  final VoidCallback onRenew;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Column(
            children: [
              Row(
                children: [
                  _Avatar(url: artist.user.avatar, size: 48.w),
                  10.hGap,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CMText.text(
                          artist.user.nickname,
                        ).setSpSize(16).setWeight(.w700).setMaxLines(1).setOverflow(.ellipsis),
                        2.vGap,
                        _CoinValueRow(
                          label: 'Talent Value:',
                          value: TextFmt.toCommaValue(artist.value),
                          labelColor: AppColors.gray9A9A9A,
                          valueColor: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                  10.hGap,
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chimo.image(AppAssets.auctionCoin, width: 14, height: 14),
                          2.hGap,
                          CMText.text(
                            TextFmt.toCommaValue(artist.contribution),
                          ).setSpSize(16).setWeight(.w700).setColor(AppColors.yellowFDE42B),
                        ],
                      ),
                      2.vGap,
                      CMText.text(
                        'Contribution',
                      ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray9A9A9A),
                    ],
                  ),
                ],
              ),
              12.vGap,
              Container(height: 1, color: AppColors.white.withValues(alpha: 0.12)),
              const Spacer(),
              Row(
                children: [
                  Chimo.image(AppAssets.auctionClock, width: 12, height: 12),
                  4.hGap,
                  Expanded(
                    child: CMText.text(
                      'Contract expires in ${artist.expiryDate} days',
                    ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray9A9A9A),
                  ),
                  CmWidget(
                        child: CMText.text(
                          'Renew',
                        ).setSpSize(12).setWeight(.w600).setColor(AppColors.black),
                      )
                      .setSize(width: 72.w, height: 28.w)
                      .setAlignment(Alignment.center)
                      .setBackground(AppColors.green1CFF8A)
                      .setRadius(14.w)
                      .setOnTap(onRenew),
                ],
              ),
            ],
          ),
        )
        .setPadding(EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 12.w))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(20.w);
  }
}

class _OtherTalentCard extends StatelessWidget {
  const _OtherTalentCard({required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Column(
            children: [
              _Avatar(url: artist.user.avatar, size: 54.w),
              10.vGap,
              CMText.text(
                artist.user.nickname,
              ).setSpSize(14).setWeight(.w700).setMaxLines(1).setOverflow(.ellipsis),
              const Spacer(),
              CMText.text(
                'Talent Value',
              ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray9A9A9A).setMaxLines(1),
              2.vGap,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chimo.image(AppAssets.auctionCoin, width: 14, height: 14),
                  2.hGap,
                  CMText.text(
                    TextFmt.toCommaValue(artist.value),
                  ).setSpSize(16).setWeight(.w700).setColor(AppColors.yellowFDE42B),
                ],
              ),
            ],
          ),
        )
        .setPadding(EdgeInsets.fromLTRB(12.w, 16.w, 12.w, 12.w))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(16.w);
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.size, this.borderColor});

  final String? url;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final avatar = AppImage.avatar(url, size: size);
    if (borderColor == null) return avatar;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor!, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: AppImage.avatar(url, size: size - 2),
    );
  }
}

class _NameWithGender extends StatelessWidget {
  const _NameWithGender({required this.user, required this.fontSize});

  final CommonUser? user;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final gender = user?.gender.toLowerCase() ?? '';
    final genderAsset = gender == 'f' || gender == 'female' || gender == 'woman'
        ? AppAssets.roomFemale
        : gender == 'm' || gender == 'male' || gender == 'man'
        ? AppAssets.roomMale
        : null;
    return Row(
      children: [
        Flexible(
          child: CMText.text(
            user?.nickname ?? '',
          ).setSpSize(fontSize).setWeight(.w700).setMaxLines(1).setOverflow(.ellipsis),
        ),
        if (genderAsset != null) ...[4.hGap, Chimo.image(genderAsset, width: 12, height: 12)],
      ],
    );
  }
}

class _CoinValueRow extends StatelessWidget {
  const _CoinValueRow({
    required this.label,
    required this.value,
    this.labelColor = AppColors.white50,
    this.valueColor = AppColors.yellowFDE42B,
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CMText.text(label).setSpSize(12).setWeight(.w400).setColor(labelColor),
        3.hGap,
        Chimo.image(AppAssets.auctionCoin, width: 12, height: 12),
        2.hGap,
        Flexible(
          child: CMText.text(value)
              .setSpSize(12)
              .setWeight(.w700)
              .setColor(valueColor)
              .setMaxLines(1)
              .setOverflow(.ellipsis),
        ),
      ],
    );
  }
}

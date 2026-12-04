import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/auction.pb.dart';
import '../../../common/models/server_client/base.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/text_fmt.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/my_agent_logic.dart';
import '../../../common/widgets/app_loading.dart';

/// My Agent。UI 对齐设计稿；数据对齐 `/artist/getAgentInfo`。
class MyAgentPage extends StatefulWidget {
  const MyAgentPage({super.key});

  @override
  State<MyAgentPage> createState() => _MyAgentPageState();
}

class _MyAgentPageState extends State<MyAgentPage> {
  late final MyAgentLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.isRegistered<MyAgentLogic>() ? Get.find<MyAgentLogic>() : Get.put(MyAgentLogic());
  }

  @override
  void dispose() {
    if (Get.isRegistered<MyAgentLogic>()) {
      Get.delete<MyAgentLogic>(force: true);
    }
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
      appBar: const AppNavBar(title: 'My Agent'),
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
            _GiftSliver(logic: logic),
          ],
        );
      }),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.logic});

  final MyAgentLogic logic;

  @override
  Widget build(BuildContext context) {
    final info = logic.info.value;
    final artist = info?.artist;
    final hasAgent = logic.hasAgent;
    final showExpire = hasAgent || info?.hasExpiryDate() == true;
    final expireText = hasAgent
        ? 'Contract expires in ${info?.expiryDate ?? 0} days'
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
                          _Avatar(url: artist?.avatar, size: 54.w, borderColor: AppColors.white50),
                          10.hGap,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _NameWithGender(user: artist, fontSize: 16),
                                4.vGap,
                                _CoinValueRow(
                                  label: 'Talent Value:',
                                  value: TextFmt.toCommaValue(info?.value),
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
                _HolderBlock(hasAgent: hasAgent, agent: hasAgent ? info?.agent : null),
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

  final MyAgentLogic logic;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CMText.text('A Gift from the Agent').setSpSize(16).setWeight(.w700),
        const Spacer(),
        CMText.text('Total').setSpSize(12).setWeight(.w400).setColor(AppColors.yellowFDE42B),
        2.hGap,
        Chimo.image(AppAssets.auctionCoin, width: 12, height: 12),
        2.hGap,
        CMText.text(
          TextFmt.toCommaValue(logic.info.value?.totalCoin),
        ).setSpSize(12).setWeight(.w700).setColor(AppColors.yellowFDE42B),
      ],
    );
  }
}

class _GiftSliver extends StatelessWidget {
  const _GiftSliver({required this.logic});

  final MyAgentLogic logic;

  @override
  Widget build(BuildContext context) {
    final gifts = logic.gifts;
    if (gifts.isEmpty) {
      return const AppEmptyHolder.empty(
        message: 'No gifts yet',
        icon: AppAssets.friendsEmpty,
      ).asSliver;
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: 12.w),
          child: _GiftCard(record: gifts[index]),
        );
      }, childCount: gifts.length),
    );
  }
}

class _GiftCard extends StatelessWidget {
  const _GiftCard({required this.record});

  final AgentGiftRecord record;

  @override
  Widget build(BuildContext context) {
    final item = record.item;
    final count = record.count <= 0 ? 1 : record.count;
    return CmWidget(
          child: Row(
            children: [
              CmWidget(
                    child: AppImage.image(
                      item.icon,
                      width: 36.w,
                      height: 36.w,
                      fit: BoxFit.contain,
                    ),
                  )
                  .setSize(width: 48.w, height: 48.w)
                  .setBackground(AppColors.black111111)
                  .setRadius(12.w)
                  .setAlignment(Alignment.center),
              10.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CMText.text(
                      '${item.name}×$count',
                    ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                    4.vGap,
                    CMText.text(TimeFmt.monthDayYearClock(record.createTime.toInt()))
                        .setSpSize(12)
                        .setWeight(.w400)
                        .setColor(AppColors.gray9A9A9A)
                        .setMaxLines(1)
                        .setOverflow(.ellipsis),
                  ],
                ),
              ),
              8.hGap,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chimo.image(AppAssets.auctionCoin, width: 14, height: 14),
                  2.hGap,
                  CMText.text(
                    '+${TextFmt.toCommaValue(record.coin)}',
                  ).setSpSize(14).setWeight(.w700).setColor(AppColors.yellowFDE42B),
                ],
              ),
            ],
          ),
        )
        .setPadding(EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.w))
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
    this.valueColor = AppColors.yellowFDE42B,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CMText.text(label).setSpSize(12).setWeight(.w400).setColor(AppColors.white50),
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

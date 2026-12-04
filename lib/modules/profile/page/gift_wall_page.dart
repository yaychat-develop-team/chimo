import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/gift_wall.pb.dart';
import '../../../common/models/server_client/user.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/gift_wall_logic.dart';
import 'gift_wall_card_detail_page.dart';
import 'gift_wall_edit_page.dart';
import 'widgets/gift_wall_cells.dart';
import 'package:chimo/common/widgets/app_image.dart';
import '../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 礼物墙详情。对齐 joyride `GiftWallPage`：等级头图 + Gift Wall / Cards 双 Tab。
class GiftWallPage extends StatefulWidget {
  const GiftWallPage({super.key, required this.targetId});

  final int targetId;

  @override
  State<GiftWallPage> createState() => _GiftWallPageState();
}

class _GiftWallPageState extends State<GiftWallPage> {
  late final GiftWallLogic logic;
  late final PageController _tabPages;
  PageController? _levelPages;
  var _levelInited = false;

  static const _diamond = LinearGradient(
    colors: [Color(0xFFFFEAD9), Color(0xFFFFFFFF), Color(0xFFC3E1FD), Color(0xFFC9C1FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    logic = GiftWallLogic.put(widget.targetId);
    _tabPages = PageController();
  }

  @override
  void dispose() {
    _tabPages.dispose();
    _levelPages?.dispose();
    GiftWallLogic.delete(widget.targetId);
    super.dispose();
  }

  void _ensureLevelPager() {
    if (_levelInited || logic.detail.value == null) return;
    _levelPages = PageController(initialPage: logic.levelIndex);
    _levelInited = true;
  }

  void _onTab(int index) {
    logic.tabIndex.value = index;
    if (_tabPages.hasClients) _tabPages.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loaded = logic.loaded;
      _ensureLevelPager();
      return AppScaffold(
        extendBody: true,
        backgroundColor: loaded ? AppColors.transparent : AppColors.purple1D1045,
        appBar: const AppNavBar(title: 'Gift Wall', foregroundColor: AppColors.white),
        body: ColoredBox(
          color: AppColors.purple14102B,
          child: logic.loading.value && !loaded
              ? const AppLoading()
              : logic.error.value.isNotEmpty && !loaded
              ? Center(
                  child: CmWidget(
                    child: CMText.text(logic.error.value).setColor(AppColors.white60),
                  ).setOnTap(logic.load),
                )
              : _body(),
        ),
      );
    });
  }

  Widget _body() {
    final levels = logic.detail.value?.levelInfo ?? const <GiftWallLevel>[];
    final gifts = logic.detail.value?.itemList.toList() ?? const <GiftItem>[];
    final cards = logic.detail.value?.cardList.toList() ?? const <CardInfo>[];
    return Stack(
      children: [
        SizedBox(
          height: 300.w,
          child: levels.isEmpty || _levelPages == null
              ? const SizedBox.shrink()
              : PageView.builder(
                  controller: _levelPages,
                  itemCount: levels.length,
                  itemBuilder: (_, i) => _levelHeader(levels[i], i == levels.length - 1),
                ),
        ),
        Positioned.fill(
          child: Container(
            margin: EdgeInsets.only(top: 289.w),
            decoration: BoxDecoration(
              color: AppColors.purple1D1045,
              image: DecorationImage(
                image: AppImage.providerOf(AppAssets.giftWallBg)!,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
              ),
            ),
            child: Column(
              children: [
                23.vGap,
                _tabs(),
                if (logic.tabIndex.value == 0)
                  Padding(
                    padding: EdgeInsets.fromLTRB(40.w, 8.w, 40.w, 0),
                    child: CMText.text('Send gifts to light up the wall and climb levels together')
                        .setSpSize(11)
                        .setColor(const Color(0xFFD5C0FF).withValues(alpha: 0.5))
                        .setTextAlign(.center),
                  ),
                Expanded(
                  child: PageView(
                    controller: _tabPages,
                    onPageChanged: (i) => logic.tabIndex.value = i,
                    children: [_giftGrid(gifts), _cardGrid(cards)],
                  ),
                ),
                if (logic.isMe && logic.tabIndex.value == 0) _editBar(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tabs() {
    final gifts = logic.tabIndex.value == 0;
    return Container(
      width: 203.w,
      height: 40.w,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AppImage.providerOf(
            gifts ? AppAssets.giftWallTabGifts : AppAssets.giftWallTabCards,
          )!,
          fit: BoxFit.fill,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _onTab(0),
              child: 40.vGap,
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _onTab(1),
              child: 40.vGap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _giftGrid(List<GiftItem> gifts) {
    if (gifts.isEmpty) {
      return Center(
        child: Chimo.image(AppAssets.giftWallEmpty, width: 160.w, height: 160.w),
      );
    }
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(10.w, 2.w, 10.w, 20.w),
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 3.w,
        crossAxisSpacing: 10.w,
        childAspectRatio: 112 / 162,
      ),
      itemCount: gifts.length,
      itemBuilder: (_, i) {
        final item = gifts[i];
        return GiftWallGiftCell(
          item: item,
          mode: GiftWallCellMode.wall,
          mine: logic.isMe,
          onSend: () => logic.sendGift(giftPrice: item.price.toInt(), giftId: item.id.toInt()),
        );
      },
    );
  }

  Widget _cardGrid(List<CardInfo> cards) {
    if (cards.isEmpty) {
      return const AppEmptyHolder.empty(
        message: 'No cards yet',
        icon: AppAssets.giftWallEmpty,
        iconWidth: 160,
        messageStyle: TextStyle(color: AppColors.white60),
      );
    }
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 20.w, 16.w, 20.w),
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 0,
        crossAxisSpacing: 10.w,
        childAspectRatio: 166 / 312,
      ),
      itemCount: cards.length,
      itemBuilder: (_, i) {
        final item = cards[i];
        return GiftWallCardCell(
          item: item,
          onTap: () => Get.to(
            () => GiftWallCardDetailPage(targetId: widget.targetId, cardId: item.id.toInt()),
          ),
        );
      },
    );
  }

  Widget _editBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 10.w, 16.w, 10.w),
        child:
            CmButton(
              CMText.text(
                'Edit Showcase',
              ).setSpSize(15).setWeight(.w700).setColor(AppColors.black1F2518),
            ).setHeight(48).setGradient(AppColors.primaryGradient).setRadius(24.w).setOnTap(
              () async {
                await Get.to(() => const GiftWallEditPage());
                await logic.load();
              },
            ),
      ),
    );
  }

  Widget _levelHeader(GiftWallLevel item, bool max) {
    final level = item.level.clamp(1, 5);
    final name = logic.targetUser.value?.nickname.trim().isNotEmpty == true
        ? logic.targetUser.value!.nickname
        : 'User';
    final avatar = logic.targetUser.value?.avatar ?? '';
    final total = item.currentLevelTotal.toInt();
    final remain = item.upgradeLevelExp.toInt();
    final progress = total <= 0 ? 0.0 : ((total - remain).toDouble() / total).clamp(0.0, 1.0);

    return CmWidget(
      child: Container(
        width: 375.w,
        height: 300.w,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AppImage.providerOf(AppAssets.giftWallLevelBg(level))!,
            fit: BoxFit.cover,
          ),
        ),
        padding: EdgeInsets.fromLTRB(32.w, 135.w, 37.w, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1.w),
                  ),
                  child: Chimo.image(
                    avatar,
                    width: 48.w,
                    height: 48.w,
                    circle: true,
                    fallbackAsset: AppAssets.avatarPlace,
                  ),
                ),
                10.hGap,
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 38.w,
                            height: 12.w,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Chimo.image(
                                  AppAssets.giftWallLevelNumBg,
                                  width: 38.w,
                                  height: 12.w,
                                  fit: BoxFit.fill,
                                ),
                                CMText.text(
                                  'Lv.$level',
                                ).setSpSize(11).setWeight(.w800).setFontStyle(.italic),
                              ],
                            ),
                          ),
                          3.hGap,
                          Flexible(
                            child: CMText.text(
                              name,
                            ).setSpSize(12).setWeight(.w700).setMaxLines(1).setOverflow(.ellipsis),
                          ),
                        ],
                      ),
                      ShaderMask(
                        shaderCallback: (rect) => _diamond.createShader(rect),
                        child: CMText.text(item.levelName).setSpSize(16).setWeight(.w900),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            18.vGap,
            if (item.status == 2)
              CMText.text('Level locked').setSpSize(10).setColor(AppColors.white50),
            if (item.status == 0)
              CMText.text(
                '$remain XP to unlock this level',
              ).setSpSize(10).setColor(AppColors.white50),
            if (item.status == 1 && max)
              CMText.text('Max level reached').setSpSize(10).setColor(AppColors.white50),
            if (item.status == 1 && !max) ...[
              CMText.text(
                '$remain experience points to the next level',
              ).setSpSize(10).setColor(AppColors.white50),
              6.vGap,
              ClipRRect(
                borderRadius: BorderRadius.circular(2.w),
                child: SizedBox(
                  height: 4.w,
                  child: Stack(
                    children: [
                      const ColoredBox(color: AppColors.white20, child: SizedBox.expand()),
                      FractionallySizedBox(
                        widthFactor: progress,
                        child: const DecoratedBox(decoration: BoxDecoration(gradient: _diamond)),
                      ),
                    ],
                  ),
                ),
              ),
              6.vGap,
              Row(
                children: [
                  _count(item.receiveGift.toInt(), item.totalGift.toInt(), 'Gifts'),
                  _count(item.unlockCard.toInt(), item.totalCard.toInt(), 'Cards'),
                ],
              ),
            ],
          ],
        ),
      ),
    ).setBackground(AppColors.purple14102B).setAlignment(Alignment.topCenter);
  }

  Widget _count(int min, int max, String title) {
    return Padding(
      padding: EdgeInsets.only(right: 20.w),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CMText.text('$min/$max').setSpSize(13).setWeight(.w700),
          3.hGap,
          CMText.text(title).setSpSize(10).setColor(AppColors.white50),
        ],
      ),
    );
  }
}

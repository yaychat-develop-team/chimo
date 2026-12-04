import 'package:chimo/common/extensions/cm_mix.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/honor.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/utils/app_toast.dart';
import '../logic/honor_display.dart';
import '../logic/my_honor_logic.dart';

/// 荣誉勋章详情：左右滑动切换、Hero、装备。
class HonorDetailPage extends StatefulWidget {
  const HonorDetailPage({
    super.key,
    required this.logic,
    required this.items,
    required this.initialIndex,
    this.showWear = false,
    this.fromTarget = false,
    this.onManageTap,
  });

  final MyHonorLogic logic;
  final List<HonorItem> items;
  final int initialIndex;
  final bool showWear;
  final bool fromTarget;
  final VoidCallback? onManageTap;

  static Future<void> open({
    required BuildContext context,
    required MyHonorLogic logic,
    required List<HonorItem> items,
    required int initialIndex,
    bool showWear = false,
    bool fromTarget = false,
    VoidCallback? onManageTap,
  }) {
    if (items.isEmpty) return Future.value();
    final index = initialIndex.clamp(0, items.length - 1);
    // 不用 FadeTransition：与 Hero 叠用会在落地时再闪一次。
    return Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) {
          return HonorDetailPage(
            logic: logic,
            items: items,
            initialIndex: index,
            showWear: showWear,
            fromTarget: fromTarget,
            onManageTap: onManageTap,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return child;
        },
      ),
    );
  }

  @override
  State<HonorDetailPage> createState() => _HonorDetailPageState();
}

class _HonorDetailPageState extends State<HonorDetailPage> {
  late final PageController _pageController;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.items.length - 1);
    _pageController = PageController(initialPage: _index, viewportFraction: 0.62);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  HonorItem get _current {
    final list = _liveItems;
    if (list.isEmpty) return widget.items[_index];
    return list[_index.clamp(0, list.length - 1)];
  }

  /// 佩戴后列表会刷新，按 hid 对齐当前项。
  List<HonorItem> get _liveItems {
    final source = widget.showWear ? widget.logic.activeList : widget.items;
    if (source.isEmpty) return widget.items;
    return List<HonorItem>.from(source);
  }

  void _syncIndexAfterReload() {
    final list = _liveItems;
    if (list.isEmpty) return;
    final hid = _current.hid;
    final next = list.indexWhere((e) => e.hid == hid);
    if (next >= 0 && next != _index) {
      setState(() => _index = next);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(next);
      }
    }
  }

  Future<void> _onEquip() async {
    final item = _current;
    final err = await widget.logic.toggleWear(item);
    if (err != null) {
      AppToast.error(err);
      return;
    }
    if (!mounted) return;
    setState(_syncIndexAfterReload);
  }

  @override
  Widget build(BuildContext context) {
    final showManage = widget.showWear && widget.logic.isMe;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: CmButton(
          const Icon(Icons.close, color: AppColors.white),
          width: 48,
          height: 48,
          onTap: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          if (showManage)
            CmButton(
              CMText.text(
                'Manage Honors',
              ).setSpSize(15).setWeight(.w500).setColor(AppColors.green1BBA77),
              padding: const EdgeInsets.all(12),
              onTap: widget.onManageTap,
            ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Chimo.image(
            AppAssets.honorDetailBg,
            width: Get.width,
            height: Get.height,
            fit: BoxFit.fill,
          ),

          Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 180.w,
                      width: Get.width,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _liveItems.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (context, i) {
                          return AnimatedBuilder(
                            animation: _pageController,
                            builder: (context, child) {
                              var scale = 1.0;
                              if (_pageController.hasClients &&
                                  _pageController.position.haveDimensions) {
                                final page = _pageController.page ?? _index.toDouble();
                                scale = (1 - (page - i).abs() * 0.18).clamp(0.78, 1.0);
                              } else if (i != _index) {
                                scale = 0.82;
                              }
                              return Transform.scale(scale: scale, child: child);
                            },
                            child: _MedalHero(
                              item: _liveItems[i],
                              // 仅当前页挂 Hero，避免 PageView 内同 tag 冲突。
                              enableHero: i == _index,
                              fromTarget: widget.fromTarget,
                            ),
                          );
                        },
                      ),
                    ),
                    40.vGap,
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    20.vGap,
                    Obx(() {
                      // wearing：佩戴态可能原地改 item.wear，不单靠列表 length。
                      widget.logic.wearing.value;
                      return _InfoBlock(item: _current);
                    }),
                    Spacer(),
                    if (showManage)
                      Container(
                        height: 52.w,
                        margin: const EdgeInsets.symmetric(horizontal: 40).copyWith(bottom: 120.w),
                        alignment: Alignment.center,
                        child: Obx(() {
                          final item = _current;
                          final valid = HonorDisplay.isValid(item);
                          final busy = widget.logic.wearing.value;
                          return _EquipButton(
                            equipped: item.wear,
                            enabled: valid && !busy,
                            busy: busy,
                            onTap: _onEquip,
                          );
                        }),
                      )
                    else
                      52.vGap,
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MedalHero extends StatelessWidget {
  const _MedalHero({required this.item, required this.enableHero, required this.fromTarget});

  final HonorItem item;
  final bool enableHero;
  final bool fromTarget;

  @override
  Widget build(BuildContext context) {
    final image = item.image.trim().isNotEmpty ? item.image : item.icon;
    // fadeIn 必须为 0：Hero 落地后若再淡入会产生闪一下。
    Widget child = Chimo.image(
      image,
      width: 200,
      height: 200,
      fit: BoxFit.contain,
      fadeIn: Duration.zero,
      gaplessPlayback: true,
    );
    if (enableHero) {
      child = Hero(
        tag: HonorDisplay.heroTag(item, fromTarget: fromTarget),
        child: Material(type: MaterialType.transparency, child: child),
      );
    }
    return Center(child: child);
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.item});

  final HonorItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 164.w,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          CMText.text(
            item.name,
          ).setSpSize(26).setWeight(.w700).setHeight(1.2).setTextAlign(.center),
          12.vGap,
          UnconstrainedBox(
            child:
                CmWidget(
                      child: CMText.text(HonorDisplay.durationBadge(item))
                          .setSpSize(12)
                          .setWeight(.w700)
                          .setColor(AppColors.rgba(19, 255, 143, 1))
                          .setHeight(1.2),
                    )
                    .setSize(height: 22.w)
                    .setPadding(const EdgeInsets.symmetric(horizontal: 12))
                    .setAlignment(Alignment.center)
                    .setBackground(AppColors.green00FEA8.withValues(alpha: 0.3))
                    .setRadius(12),
          ),
          14.vGap,
          CMText.text(item.content)
              .setSpSize(14)
              .setWeight(.w400)
              .setColor(AppColors.gray9A9A9A)
              .setHeight(1.4)
              .setTextAlign(.center),
          10.vGap,
          CMText.text(HonorDisplay.obtainedLabel(item))
              .setSpSize(13)
              .setWeight(.w400)
              .setColor(AppColors.gray6E6E6E)
              .setHeight(1.3)
              .setTextAlign(.center),
        ],
      ),
    );
  }
}

class _EquipButton extends StatelessWidget {
  const _EquipButton({
    required this.equipped,
    required this.enabled,
    required this.busy,
    required this.onTap,
  });

  final bool equipped;
  final bool enabled;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = equipped ? 'Equipped' : 'Equip Now';
    if (equipped) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: CmButton(
          busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.green00FEA8),
                )
              : CMText.text(label).setSpSize(17).setWeight(.w700).setColor(AppColors.green00FEA8),
          border: Border.all(color: AppColors.green00FEA8, width: 1.5),
          borderRadius: BorderRadius.circular(28),
          enabled: enabled,
          onTap: onTap,
        ),
      );
    }

    return CmButton(
      busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.black),
            )
          : CMText.text(label).setSpSize(17).setWeight(.w700).setColor(AppColors.black),
      width: double.infinity,
      height: 52,
      background: enabled ? null : AppColors.green00FEA8.withValues(alpha: 0.35),
      gradient: enabled
          ? const LinearGradient(colors: [AppColors.green00F875, AppColors.green00FEA8])
          : null,
      borderRadius: BorderRadius.circular(28),
      onTap: enabled ? onTap : null,
    );
  }
}

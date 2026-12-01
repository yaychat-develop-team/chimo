import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:forya_pag/pag.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/constants/app_links.dart';
import '../../../common/models/server_client/car.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/blind_box_logic.dart';

/// 座驾盲盒。对齐 joyride 生产页 `BlindBoxMainPage` + `BlindBoxSubPage`（全屏 PAG）。
///
/// 注意：`downgrade/BlindNormalPage` 等静态降级页已废弃，不要再按那套 UI 复刻。
class BlindBoxPage extends StatefulWidget {
  const BlindBoxPage({super.key, this.refer = 'garage'});

  final String refer;

  @override
  State<BlindBoxPage> createState() => _BlindBoxPageState();
}

class _BlindBoxPageState extends State<BlindBoxPage> {
  late final BlindBoxLogic logic;
  late final PageController _pages;

  @override
  void initState() {
    super.initState();
    logic = Get.put(BlindBoxLogic(refer: widget.refer));
    _pages = PageController();
  }

  @override
  void dispose() {
    _pages.dispose();
    Get.delete<BlindBoxLogic>(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black,
      extendBody: true,
      appBar: AppNavBar(
        title: '',
        trailing: GestureDetector(
          onTap: () => AppJumper.toWeb(url: AppLinks.blindBoxHelp, title: 'Rules'),
          child: UnconstrainedBox(
            child: Container(
              height: 24,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: const BoxDecoration(
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(12),
                  bottomStart: Radius.circular(12),
                ),
                color: Color(0x26FFFFFF),
              ),
              child: const Text(
                'Rules',
                style: TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (logic.loading.value && logic.boxes.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: AppColors.white));
        }
        final err = logic.error.value;
        if (err != null && logic.boxes.isEmpty) {
          return AppEmptyHolder.error(message: err, onRetry: logic.load);
        }
        if (logic.boxes.isEmpty) {
          return const AppEmptyHolder.empty(
            message: 'No blind box available',
            icon: AppAssets.friendsEmpty,
          );
        }
        final count = logic.boxes.length;
        final index = logic.pageIndex.value;
        return Stack(
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: count,
              onPageChanged: logic.onPageChanged,
              itemBuilder: (context, i) {
                final before = count > 1
                    ? logic.boxes[(i - 1 + count) % count].couponCount.toInt()
                    : 0;
                final after = count > 1 ? logic.boxes[(i + 1) % count].couponCount.toInt() : 0;
                return _TierPage(
                  box: logic.boxes[i],
                  refer: widget.refer,
                  beforeCount: before,
                  afterCount: after,
                );
              },
            ),
            if (count > 1) ...[
              _sideTap(
                left: true,
                onTap: () {
                  // 对齐 joyride：绕回时 jump，否则 animate。
                  final next = (index - 1 + count) % count;
                  if (next == count - 1) {
                    _pages.jumpToPage(next);
                  } else {
                    _pages.animateToPage(
                      next,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.linear,
                    );
                  }
                },
              ),
              _sideTap(
                left: false,
                onTap: () {
                  final next = (index + 1) % count;
                  if (next == 0) {
                    _pages.jumpToPage(next);
                  } else {
                    _pages.animateToPage(
                      next,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.linear,
                    );
                  }
                },
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _sideTap({required bool left, required VoidCallback onTap}) {
    // 对齐 joyride 主页左右透明热区。
    return PositionedDirectional(
      start: left ? 0 : null,
      end: left ? null : 0,
      top: MediaQuery.sizeOf(context).height / 2 - 30,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(width: 121, height: 99),
      ),
    );
  }
}

class _TierPage extends StatefulWidget {
  const _TierPage({
    required this.box,
    required this.refer,
    required this.beforeCount,
    required this.afterCount,
  });

  final CarBlindBoxGetListRspData_CarBlindBox box;
  final String refer;
  final int beforeCount;
  final int afterCount;

  @override
  State<_TierPage> createState() => _TierPageState();
}

class _TierPageState extends State<_TierPage> {
  late final String _tag;
  late final BlindBoxTierLogic logic;

  @override
  void initState() {
    super.initState();
    _tag = widget.box.id.toString();
    logic = Get.put(BlindBoxTierLogic(widget.box, refer: widget.refer), tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<BlindBoxTierLogic>(tag: _tag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Obx(() {
      final st = logic.state.value;
      return Stack(
        alignment: Alignment.topCenter,
        children: [
          // 待机 PAG。对齐 joyride `normalAssets`。
          if (st == 0)
            PAGView.asset(
              logic.normalPag,
              width: size.width,
              height: size.height,
              autoPlay: true,
              repeatCount: PAGView.REPEAT_COUNT_LOOP,
              texts: [logic.markingText, ''],
            ),
          if (widget.beforeCount > 0)
            PositionedDirectional(
              top: 430.h,
              start: 10.w,
              child: _CouponDot(count: widget.beforeCount),
            ),
          if (widget.afterCount > 0)
            PositionedDirectional(
              top: 430.h,
              end: 10.w,
              child: _CouponDot(count: widget.afterCount),
            ),
          if (widget.box.couponCount > 0 && st == 0)
            PositionedDirectional(
              top: 500.h,
              child: Container(
                width: 200,
                height: 49,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppAssets.mountBlindCouponBg),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${widget.box.couponCount} free',
                          style: const TextStyle(
                            color: Color(0xFFFFE43A),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const TextSpan(
                          text: ' car lucky draw!',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          // 开箱热区。对齐 joyride top: 550.h。
          if (st == 0)
            PositionedDirectional(
              top: 550.h,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: logic.opening.value ? null : logic.openBox,
                child: SizedBox(width: 150.w, height: 50.h),
              ),
            ),
          // 开箱 PAG。对齐 joyride `openingAssets`。
          if (st >= 1)
            PAGView.asset(
              logic.openingPag,
              width: size.width,
              height: size.height,
              autoPlay: true,
              texts: [logic.carInfoText.value],
              imgs: [logic.carImgUrl.value],
              onAnimationEnd: logic.onOpeningEnded,
            ),
          if (st == 2)
            PositionedDirectional(
              top: 520.h,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: logic.opening.value ? null : logic.activateAndDrive,
                child: SizedBox(width: 220.w, height: 70.h),
              ),
            ),
          if (st == 2)
            Positioned(
              bottom: 150,
              child: GestureDetector(
                onTap: logic.closeBox,
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x99FFFFFF)),
                  ),
                  child: const Icon(Icons.close_rounded, color: Color(0x99FFFFFF), size: 24),
                ),
              ),
            ),
          if (logic.opening.value && st == 0)
            const Center(child: CircularProgressIndicator(color: AppColors.white)),
        ],
      );
    });
  }
}

class _CouponDot extends StatelessWidget {
  const _CouponDot({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final text = count > 99 ? '99+' : '$count';
    return Container(
      constraints: BoxConstraints(minWidth: 18.w, minHeight: 18.w),
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Color(0xFFFF3B30), shape: BoxShape.circle),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

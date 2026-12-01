import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/car.pb.dart';
import '../../../common/models/server_client/common/car.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/knapsack_logic.dart';

/// 座驾车卡背包。对齐 joyride `KnapsackScreen`。
class KnapsackPage extends StatefulWidget {
  const KnapsackPage({super.key});

  @override
  State<KnapsackPage> createState() => _KnapsackPageState();
}

class _KnapsackPageState extends State<KnapsackPage> {
  late final KnapsackLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(KnapsackLogic());
  }

  @override
  void dispose() {
    Get.delete<KnapsackLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black0F0F0F,
      backdrop: Chimo.image(
        AppAssets.mountPageBg,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
      ),
      appBar: const AppNavBar(
        title: 'Knapsack',
        titleStyle: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      body: Obx(_buildBody),
    );
  }

  Widget _buildBody() {
    if (logic.loading.value && logic.cards.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1CFF8A));
    }
    final err = logic.error.value;
    if (err != null && logic.cards.isEmpty) {
      return AppEmptyHolder.error(message: err, onRetry: logic.load);
    }
    if (logic.cards.isEmpty) {
      return const AppEmptyHolder.empty(
        message: 'Go get your mount',
        icon: AppAssets.friendsEmpty,
      );
    }
    return AppPullRefresh(
      onRefresh: logic.load,
      accentColor: AppColors.green1CFF8A,
      padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 16.w),
      slivers: [
        SliverList.separated(
          itemCount: logic.cards.length,
          separatorBuilder: (_, _) => SizedBox(height: 16.w),
          itemBuilder: (context, index) {
            final card = logic.cards[index];
            return _CardTile(
              card: card,
              busy: logic.acting.value,
              onOpen: () => logic.activate(card.id),
            );
          },
        ),
      ],
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.busy, required this.onOpen});

  final CarCardGetListRspData_UserCarCard card;
  final bool busy;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final meta = card.carMetaInfo;
    return Container(
      width: 343.w,
      height: 136.w,
      padding: EdgeInsetsDirectional.only(start: 16.w, top: 30.w, end: 16.w),
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(AppAssets.mountCardBg), fit: BoxFit.fill),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4.w),
                child: ColoredBox(
                  color: AppColors.black,
                  child: AppImage.image(
                    meta.rightImgLink,
                    width: 120.w,
                    height: 88.w,
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              PositionedDirectional(
                end: 6.w,
                bottom: 8.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: const Color(0xFFFDF652).withValues(alpha: 0.1),
                  ),
                  child: Text(
                    '×${card.num}',
                    style: const TextStyle(
                      color: Color(0xFFFDF652),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: SizedBox(
              height: 88.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          meta.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      _levelBadge(meta.level),
                    ],
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    '${card.days} days',
                    style: const TextStyle(color: AppColors.white70, fontSize: 12),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: busy ? null : onOpen,
                    child: Container(
                      height: 28.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCBE00),
                        borderRadius: BorderRadius.circular(4.w),
                      ),
                      child: const Text(
                        'Open now',
                        style: TextStyle(
                          color: Color(0xFF111111),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _levelBadge(CarLevel level) {
    final asset = switch (level) {
      CarLevel.SSS => AppAssets.mountLevelSss,
      CarLevel.SS => AppAssets.mountLevelSs,
      CarLevel.S => AppAssets.mountLevelS,
      CarLevel.A => AppAssets.mountLevelA,
      CarLevel.B => AppAssets.mountLevelB,
      _ => null,
    };
    if (asset == null) return const SizedBox.shrink();
    return Chimo.image(asset, height: 16.w, fit: BoxFit.contain);
  }
}

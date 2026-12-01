import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/common/car.pb.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/app_colors.dart';
import '../../../app/app_jumper.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/mine_cars_logic.dart';
import '../widgets/car_renew_sheet.dart';

/// 我的车库 / Mount。对齐 joyride `MineCarsPage`。
class MineCarsPage extends StatefulWidget {
  const MineCarsPage({super.key});

  @override
  State<MineCarsPage> createState() => _MineCarsPageState();
}

class _MineCarsPageState extends State<MineCarsPage> {
  late final MineCarsLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(MineCarsLogic());
  }

  @override
  void dispose() {
    Get.delete<MineCarsLogic>();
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
      appBar: AppNavBar(
        title: 'My Garage',
        titleStyle: const TextStyle(
          color: AppColors.white,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        trailing: TextButton(
          onPressed: () async {
            await AppJumper.toMountKnapsack();
            await logic.load();
          },
          child: const Text(
            'Knapsack',
            style: TextStyle(
              color: AppColors.green1CFF8A,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(child: Obx(_buildBody)),
          _bottomBanner(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (logic.loading.value && logic.cars.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green1CFF8A));
    }
    final err = logic.error.value;
    if (err != null && logic.cars.isEmpty) {
      return AppEmptyHolder.error(message: err, onRetry: logic.load);
    }
    if (logic.cars.isEmpty) {
      return const AppEmptyHolder.empty(message: 'Go get your mount', icon: AppAssets.friendsEmpty);
    }
    return AppPullRefresh(
      onRefresh: logic.load,
      accentColor: AppColors.green1CFF8A,
      padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 16.w),
      slivers: [
        SliverList.separated(
          itemCount: logic.cars.length,
          separatorBuilder: (_, _) => SizedBox(height: 16.w),
          itemBuilder: (context, index) => _CarTile(
            car: logic.cars[index],
            onDrive: () => logic.drive(logic.cars[index]),
            onRenew: () => _openRenew(logic.cars[index]),
          ),
        ),
      ],
    );
  }

  Future<void> _openRenew(UserCar car) async {
    if (car.isHideRenewButton) return;
    final ok = await logic.loadRenewalPlans(car.id);
    if (!ok || !mounted) return;
    await AppBottomSheet.show(
      isScrollControlled: true,
      child: CarRenewSheet(logic: logic, car: car),
    );
  }

  Widget _bottomBanner() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              if (logic.couponCount.value <= 0) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.only(bottom: 8.w),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${logic.couponCount.value} free car lucky draw!',
                    style: const TextStyle(
                      color: Color(0xFFFFE43A),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }),
            GestureDetector(
              onTap: () async {
                // 对齐 joyride：`BlindBoxMainPage.show(refer: "garage")`，返回后刷新车库与券。
                await AppJumper.toMountBlindBox(refer: 'garage');
                if (!mounted) return;
                await logic.load();
              },
              child: Chimo.image(AppAssets.mountBanner, width: 343.w, fit: BoxFit.fitWidth),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarTile extends StatelessWidget {
  const _CarTile({required this.car, required this.onDrive, required this.onRenew});

  final UserCar car;
  final VoidCallback onDrive;
  final VoidCallback onRenew;

  @override
  Widget build(BuildContext context) {
    final meta = car.carMetaInfo;
    final canDrive = !car.expired && !car.driving;
    final driveLabel = car.expired
        ? 'Expired'
        : car.driving
        ? 'Driving'
        : 'Drive';
    final expire = car.expireTime.toInt();
    final expireText = expire <= 0 ? '' : '${TimeFmt.monthDayYearClock(expire)} invalid';

    return Container(
      width: 343.w,
      height: 136.w,
      padding: EdgeInsetsDirectional.only(start: 16.w, top: 30.w, end: 16.w),
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(AppAssets.mountCardBg), fit: BoxFit.fill),
      ),
      child: Row(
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
                      _CarLevelBadge(level: meta.level),
                    ],
                  ),
                  SizedBox(height: 4.w),
                  if (expireText.isNotEmpty)
                    Text(
                      expireText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.white70, fontSize: 12.sp, height: 1.2),
                    ),
                  const Spacer(),
                  Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [
                      GestureDetector(
                        onTap: canDrive ? onDrive : null,
                        child: Opacity(
                          opacity: canDrive ? 1 : 0.3,
                          child: Container(
                            width: 96.w,
                            height: 28.w,
                            alignment: AlignmentDirectional.centerStart,
                            padding: EdgeInsetsDirectional.only(start: 24.w),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(AppAssets.mountBtnDrive),
                                fit: BoxFit.fill,
                              ),
                            ),
                            child: Text(
                              driveLabel,
                              style: const TextStyle(
                                color: Color(0xFFFCBE00),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: car.isHideRenewButton ? null : onRenew,
                        child: Opacity(
                          opacity: car.isHideRenewButton ? 0.2 : 1,
                          child: Container(
                            width: 96.w,
                            height: 28.w,
                            margin: EdgeInsetsDirectional.only(start: 92.w),
                            alignment: AlignmentDirectional.centerStart,
                            padding: EdgeInsetsDirectional.only(start: 24.w),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(AppAssets.mountBtnRenew),
                                fit: BoxFit.fill,
                              ),
                            ),
                            child: const Text(
                              'Battery',
                              style: TextStyle(
                                color: Color(0xFF111111),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarLevelBadge extends StatelessWidget {
  const _CarLevelBadge({required this.level});

  final CarLevel level;

  @override
  Widget build(BuildContext context) {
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

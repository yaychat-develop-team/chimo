import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/models/server_client/common/car.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_image.dart';
import '../logic/mine_cars_logic.dart';

/// 座驾续期弹层。对齐 joyride `CarportBottomSheetWidget`。
class CarRenewSheet extends StatelessWidget {
  const CarRenewSheet({super.key, required this.logic, required this.car});

  final MineCarsLogic logic;
  final UserCar car;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final meta = car.carMetaInfo;
    final expire = car.expireTime.toInt();
    final expireText = expire <= 0 ? '' : TimeFmt.monthDayYearClock(expire);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1D1D26),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 20.w, 16.w, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'Battery Life',
                    style: TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 20.w),
                const Text(
                  'Extend the validity of your mount.',
                  style: TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10.w),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4.w),
                      child: ColoredBox(
                        color: AppColors.black.withValues(alpha: 0.38),
                        child: AppImage.image(
                          meta.rightImgLink,
                          width: 120.w,
                          height: 78.w,
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                    ),
                    SizedBox(width: 15.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta.name,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (expireText.isNotEmpty)
                            Text(
                              'Valid until: $expireText',
                              style: const TextStyle(color: AppColors.white70, fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.w),
                const Text(
                  'Battery life days',
                  style: TextStyle(color: AppColors.white, fontSize: 14),
                ),
                SizedBox(height: 10.w),
                Obx(() {
                  final selectedId = logic.selectedPlan.value?.id;
                  return Wrap(
                    spacing: 6.w,
                    runSpacing: 8.w,
                    children: [
                      for (final plan in logic.plans)
                        GestureDetector(
                          onTap: () => logic.selectPlan(plan),
                          child: Container(
                            width: 110.w,
                            height: 48.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: plan.id == selectedId
                                  ? const Color(0x1AFDF652)
                                  : AppColors.white10,
                              border: plan.id == selectedId
                                  ? Border.all(color: AppColors.green1CFF8A)
                                  : null,
                            ),
                            child: Text(
                              '${plan.days} days',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
                SizedBox(height: 24.w),
              ],
            ),
          ),
          Obx(() {
            final plan = logic.selectedPlan.value;
            final price = plan == null
                ? '-'
                : (plan.hasAct() ? plan.act.actPrice : plan.price).toString();
            final days = plan?.days ?? 0;
            return Container(
              padding: EdgeInsets.fromLTRB(16.w, 10.w, 16.w, 10.w + bottom),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.white10, const Color(0x00999999)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.w)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$price Coins',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Battery life $days days',
                          style: const TextStyle(color: AppColors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: plan == null || logic.acting.value
                        ? null
                        : () async {
                            final ok = await logic.renew(car);
                            if (ok && context.mounted) Get.back();
                          },
                    child: Container(
                      width: 136.w,
                      height: 42.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.green1CFF8A,
                        borderRadius: BorderRadius.circular(21.w),
                      ),
                      child: logic.acting.value
                          ? SizedBox(
                              width: 18.w,
                              height: 18.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.black,
                              ),
                            )
                          : const Text(
                              'Renew',
                              style: TextStyle(
                                color: AppColors.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

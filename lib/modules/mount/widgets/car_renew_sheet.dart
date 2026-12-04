import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/models/server_client/common/car.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_image.dart';
import '../logic/mine_cars_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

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
                Center(child: CMText.text('Battery Life').setSpSize(16).setWeight(.w600)),
                20.vGap,
                CMText.text('Extend the validity of your mount.').setSpSize(14).setWeight(.w400),
                10.vGap,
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
                    15.hGap,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CMText.text(meta.name).setSpSize(16).setWeight(.w600),
                          6.vGap,
                          if (expireText.isNotEmpty)
                            CMText.text(
                              'Valid until: $expireText',
                            ).setSpSize(12).setColor(AppColors.white70),
                        ],
                      ),
                    ),
                  ],
                ),
                20.vGap,
                CMText.text('Battery life days').setSpSize(14),
                10.vGap,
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
                            child: CMText.text('${plan.days} days').setSpSize(16).setWeight(.w600),
                          ),
                        ),
                    ],
                  );
                }),
                24.vGap,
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
                        CMText.text('$price Coins').setSpSize(16).setWeight(.w600),
                        2.vGap,
                        CMText.text(
                          'Battery life $days days',
                        ).setSpSize(12).setColor(AppColors.white70),
                      ],
                    ),
                  ),
                  CmWidget(
                        child: logic.acting.value
                            ? SizedBox(
                                width: 18.w,
                                height: 18.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.black,
                                ),
                              )
                            : CMText.text(
                                'Renew',
                              ).setSpSize(15).setWeight(.w700).setColor(AppColors.black),
                      )
                      .setSize(width: 136.w, height: 42.w)
                      .setAlignment(Alignment.center)
                      .setBackground(AppColors.green1CFF8A)
                      .setRadius(21.w)
                      .setOnTap(
                        plan == null || logic.acting.value
                            ? null
                            : () async {
                                final ok = await logic.renew(car);
                                if (ok && context.mounted) Get.back();
                              },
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

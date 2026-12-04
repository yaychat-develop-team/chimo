import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../service/room_service.dart';
import '../logic/turntable_logic.dart';
import 'turntable_wheel.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 转盘全屏蒙层。对齐 joyride `RoomTurntableWidget`。
class TurntableOverlay extends StatelessWidget {
  const TurntableOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TurntableLogic>()) return const SizedBox.shrink();
    final logic = Get.find<TurntableLogic>();
    return Obx(() {
      // tick：_info 非 obs，靠 tick 驱动展示刷新。
      logic.tick.value;
      if (!logic.show) return const SizedBox.shrink();
      final info = logic.info;
      if (info == null) return const SizedBox.shrink();
      final status = logic.status.value;
      final room = RoomService.findOrNull();
      return ColoredBox(
        color: Colors.black.withValues(alpha: 0.8),
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  TurntableWheel(
                    info: info,
                    status: status,
                    stopId: logic.stopId,
                    onBtnTap: () {
                      if (logic.isRotating) return;
                      logic.start();
                    },
                    onRotateStop: logic.onRotateStop,
                  ),
                  Positioned(
                    top: 18.w,
                    right: 20.w,
                    child: CmWidget(
                      child: Chimo.image(AppAssets.turntableHide, width: 28, height: 28),
                    ).setOnTap(logic.hide),
                  ),
                ],
              ),
              if (room?.isStaff ?? false)
                CmWidget(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chimo.image(AppAssets.turntableClose, width: 20, height: 20),
                          4.hGap,
                          CMText.text('End Game').setSpSize(14).setWeight(.w500),
                        ],
                      ),
                    )
                    .setPadding(EdgeInsets.symmetric(horizontal: 32.w, vertical: 8.w))
                    .setBackground(const Color(0x80270140))
                    .setRadius(24.w)
                    .setBorder(Border.all(color: Colors.white38))
                    .setOnTap(() async {
                      await logic.disable();
                    }),
            ],
          ),
        ),
      );
    });
  }
}

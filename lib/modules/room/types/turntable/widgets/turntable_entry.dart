import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/chimo.dart';
import '../logic/turntable_logic.dart';

/// 转盘收起后的入口。对齐 joyride `TurntableEntryWidget`。
class TurntableEntry extends StatelessWidget {
  const TurntableEntry({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<TurntableLogic>()) return const SizedBox.shrink();
    final logic = Get.find<TurntableLogic>();
    return Obx(() {
      // tick：_info 非 obs，靠 tick 驱动展开/收起后的入口刷新。
      logic.tick.value;
      if (!logic.enabled || logic.visible.value) return const SizedBox.shrink();
      return CmWidget(
        child: Chimo.image(AppAssets.turntableEntry, width: 60, height: 60),
      ).setPadding(const EdgeInsets.only(top: 4)).setOnTap(logic.reveal);
    });
  }
}

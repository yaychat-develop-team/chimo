import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/utils/chimo.dart';
import '../../model/me_menu_data.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 个人中心 More Features 左侧抽屉。
class MeFeaturesDrawer extends StatelessWidget {
  const MeFeaturesDrawer({super.key, required this.onItemTap});

  final ValueChanged<QuickAccessItem> onItemTap;

  static Future<void> show({required ValueChanged<QuickAccessItem> onItemTap}) {
    return Get.generalDialog<void>(
      barrierLabel: 'More Features',
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) => MeFeaturesDrawer(onItemTap: onItemTap),
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(curved),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * 0.84;
    final items = MeMenuData.features;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(onTap: Get.back, behavior: HitTestBehavior.opaque),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: CmWidget(
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.only(top: 8.w, bottom: 16.w),
                        itemCount: items.length,
                        itemBuilder: (context, index) => _row(items[index]),
                      ),
                    ),
                  ],
                ),
              ),
            ).setSize(width: width, height: double.infinity).setBackground(AppColors.black111DE5),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.w, 12.w, 8.w),
      child: Row(
        children: [
          Expanded(
            child: CMText.text('More Features').setSpSize(20).setWeight(.w800).setHeight(1.2),
          ),
          CmWidget(
            child: Icon(Icons.close, color: AppColors.white, size: 22.w),
          ).setSize(width: 36.w, height: 36.w).setOnTap(Get.back),
        ],
      ),
    );
  }

  Widget _row(QuickAccessItem item) {
    return CmWidget(
          child: Row(
            children: [
              item.id == 'reveal_card'
                  ? Icon(Icons.lock_outline_rounded, color: AppColors.white, size: 22.w)
                  : Chimo.image(item.iconAsset, width: 22.w, height: 22.w, fit: BoxFit.contain),
              14.hGap,
              Expanded(
                child: CMText.text(item.label)
                    .setSpSize(15)
                    .setWeight(.w500)
                    .setHeight(1.2)
                    .setMaxLines(1)
                    .setOverflow(.ellipsis),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.white60, size: 22.w),
            ],
          ),
        )
        .setPadding(EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.w))
        .setOnTap(() => onItemTap(item));
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common/constants/app_assets.dart';
import 'package:chimo/common/widgets/app_image.dart';

/// 会话列表情侣等级标。对齐 joyride `RomanceLevelTag`。
class RomanceLevelTag extends StatelessWidget {
  const RomanceLevelTag(this.level, {super.key});

  final int level;

  @override
  Widget build(BuildContext context) {
    if (level < 1 || level > 9) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: AppImage.image(AppAssets.romanceLevel(level), height: 16.w, fit: BoxFit.contain),
    );
  }
}

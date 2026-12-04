import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/chimo.dart';
import 'cp_rank_sheet.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 顶栏 Heart Rank 入口胶囊。
class CpHeartListPill extends StatelessWidget {
  const CpHeartListPill({super.key});

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Chimo.image(AppAssets.cpRankIcon, width: 10, height: 10),
              3.hGap,
              CMText.text('Heart Rank').setSpSize(10).setHeight(1),
            ],
          ),
        )
        .setSize(height: 22.w)
        .setPadding(const EdgeInsets.symmetric(horizontal: 8))
        .setAlignment(Alignment.center)
        .setBackground(AppColors.black30)
        .setRadius(11)
        .setOnTap(() => CpRankSheet.show());
  }
}

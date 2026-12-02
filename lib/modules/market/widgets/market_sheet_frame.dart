import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/widgets/app_image.dart';

/// 市集底部弹层外壳：深色底 + 顶部光晕图 + 顶部圆角。
class MarketSheetFrame extends StatelessWidget {
  const MarketSheetFrame({
    super.key,
    required this.height,
    required this.padding,
    required this.child,
  });

  /// 设计稿高度（未乘 `.w`）。
  final double height;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height.w,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF030304),
        image: DecorationImage(
          image: AppImage.providerOf(AppAssets.marketAlertTopBg)!,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.w)),
      ),
      padding: padding,
      child: child,
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/cm_text.dart';

/// 标签胶囊。可点选的用 [selectable]，只展示的传入 [child]。
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.child,
    this.color = AppColors.black2A2A2A,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    this.radius = 14,
    this.borderColor,
  });

  factory TagChip.selectable({
    Key? key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return TagChip(
      key: key,
      onTap: onTap,
      color: AppColors.black2A2A2A,
      borderColor: selected ? AppColors.green1BBA77 : AppColors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      radius: 20,
      child: CMText.text(label).setSpSize(14).setWeight(.w500).setColor(AppColors.grayC8C8C8),
    );
  }

  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(this.radius);
    if (onTap == null) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(color: color, borderRadius: radius),
        child: child,
      );
    }
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          border: borderColor == null ? null : Border.all(color: borderColor!, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

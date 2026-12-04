import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';

/// 简介展开/折叠芯片；已加入样式为深绿底 + 亮绿字。
class GroupDescToggleChip extends StatelessWidget {
  const GroupDescToggleChip({
    super.key,
    required this.expanded,
    required this.joinedStyle,
    required this.onTap,
  });

  final bool expanded;
  final bool joinedStyle;
  final VoidCallback onTap;

  static const Color _joinedBg = AppColors.green1A3A28;
  static const Color _joinedFg = AppColors.greenB8FF6A;

  @override
  Widget build(BuildContext context) {
    final bg = joinedStyle ? _joinedBg : Colors.white.withValues(alpha: 0.12);
    final fg = joinedStyle ? _joinedFg : AppColors.white;

    return CmWidget(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CMText.text(
                // forya 始终将该芯片标为 "See More"（上 = 折叠，下 = 展开）。
                'See More',
              ).setSpSize(12).setWeight(.w600).setColor(fg),
              Icon(expanded ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: fg, size: 20),
            ],
          ),
        )
        .setPadding(const EdgeInsets.fromLTRB(12, 5, 8, 5))
        .setBackground(bg)
        .setRadius(20)
        .setOnTap(onTap);
  }
}

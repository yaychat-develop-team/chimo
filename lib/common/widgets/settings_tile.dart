import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/cm_text.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 设置 / 帮助 / 隐私等带箭头的列表行。
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final trailing = (subtitle ?? '').trim();
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(child: CMText.text(title, style: CMText.field)),
            if (trailing.isNotEmpty) ...[
              Flexible(
                child: CMText.text(
                  trailing,
                  style: CMText.body,
                ).setMaxLines(1).setOverflow(TextOverflow.ellipsis).setTextAlign(TextAlign.right),
              ),
              4.hGap,
            ],
            if (showChevron)
              const Icon(Icons.chevron_right_rounded, color: AppColors.gray9A9A9A, size: 22),
          ],
        ),
      ),
    );
  }
}

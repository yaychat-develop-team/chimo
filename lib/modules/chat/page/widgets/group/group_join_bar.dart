import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';

/// 未加入时替代输入栏的那条「Join Community」。
class GroupJoinBar extends StatelessWidget {
  const GroupJoinBar({super.key, required this.bottomInset, required this.onTap});

  final double bottomInset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottomInset),
        child: CmButton(
          CMText.text('Join Community').setSpSize(17).setWeight(.w800).setColor(Colors.black),
          height: 52,
          background: AppColors.green1CFF8A,
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
        ),
      ),
    );
  }
}

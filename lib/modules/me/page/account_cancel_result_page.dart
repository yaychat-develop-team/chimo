import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 已提交的注销账号审核状态（对齐 forya AccountCancelResultPage）。
class AccountCancelResultPage extends StatelessWidget {
  const AccountCancelResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(
        title: 'Cancel Account',
        titleStyle: const TextStyle(
          color: AppColors.gray333333,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          children: [
            133.vGap,
            _ReviewBadge(),
            25.vGap,
            CMText.text('Application for account cancellation is under review.')
                .setSpSize(20)
                .setWeight(.w500)
                .setColor(AppColors.gray333333)
                .setHeight(1.35)
                .setTextAlign(.center),
            30.vGap,
            CMText.text(
              'The application for account cancellation has been submitted successfully. The staff will complete the review within 15 working days. Once the review is approved, the user can confirm again to complete the cancellation successfully.',
            ).setSpSize(12).setWeight(.w500).setColor(AppColors.gray9A9A9A).setHeight(1.45),
          ],
        ),
      ),
    );
  }
}

/// 黄色审核徽章，对齐 forya `ic_accountapprove` 样式。
class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 69,
      height: 69,
      child: CustomPaint(painter: _ReviewBadgePainter()),
    );
  }
}

class _ReviewBadgePainter extends CustomPainter {
  const _ReviewBadgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    canvas.drawCircle(center, radius, Paint()..color = AppColors.yellowFFD400);

    // 白色表针（审核中标记）。
    final hand = Paint()
      ..color = Colors.white
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final short = radius * 0.28;
    final long = radius * 0.42;
    canvas.drawLine(center, center + Offset(0, -short), hand);
    canvas.drawLine(center, center + Offset(long * math.cos(-0.4), long * math.sin(-0.4)), hand);

    canvas.drawCircle(center, 3.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

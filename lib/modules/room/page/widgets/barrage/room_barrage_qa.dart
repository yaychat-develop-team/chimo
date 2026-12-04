import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

class RoomBarrageQaBody extends StatelessWidget {
  const RoomBarrageQaBody({super.key, required this.host});

  final RoomBarrageHost host;

  @override
  Widget build(BuildContext context) {
    final qa = host.message.qa;
    if (qa == null) return const SizedBox.shrink();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white8,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(12),
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          4.vGap,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: CMText.text(qa.question).setSpSize(12),
          ),
          6.vGap,
          CmWidget()
              .setSize(height: 0.5)
              .setMargin(const EdgeInsets.symmetric(horizontal: 8))
              .setBackground(AppColors.white20),
          6.vGap,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text.rich(
              TextSpan(
                style: const TextStyle(color: AppColors.white, fontSize: 12),
                children: [
                  const TextSpan(text: 'I choose '),
                  TextSpan(
                    text: qa.answer,
                    style: const TextStyle(color: AppColors.green29EEAA),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

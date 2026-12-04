import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

class RoomBarrageActivityBody extends StatelessWidget {
  const RoomBarrageActivityBody({super.key, required this.host});

  final RoomBarrageHost host;

  @override
  Widget build(BuildContext context) {
    final message = host.message;
    return GestureDetector(
      onTap: () => host.openLink(message.link),
      child: Container(
        width: 222,
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(12),
          ),
          gradient: AppColors.roomActivityFill,
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppColors.roomActivityIcon,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Chimo.image(message.cover, width: 50, fit: BoxFit.fitWidth),
            ),
            10.hGap,
            Flexible(
              child: CMText.text(
                "Don't miss out on this great event. Come join me now!",
              ).setSpSize(12),
            ),
          ],
        ),
      ),
    );
  }
}

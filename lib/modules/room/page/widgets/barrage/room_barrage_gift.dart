import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../model/room_message.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

class RoomBarrageGiftBody extends StatelessWidget {
  const RoomBarrageGiftBody({super.key, required this.host});

  final RoomBarrageHost host;

  RoomMessage get message => host.message;

  @override
  Widget build(BuildContext context) {
    final bubble = host.bubble(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CMText.text('Send ').setSpSize(12),
                    Flexible(
                      child: CmWidget(
                        child: CMText.text(message.giftTo)
                            .setSpSize(12)
                            .setWeight(.w600)
                            .setColor(AppColors.yellowFFD400)
                            .setMaxLines(1)
                            .setOverflow(.ellipsis),
                      ).setOnTap(host.openGiftTo),
                    ),
                  ],
                ),
                2.vGap,
                CMText.text(
                  message.giftName,
                ).setSpSize(12).setColor(AppColors.white70).setMaxLines(1).setOverflow(.ellipsis),
              ],
            ),
          ),
          6.hGap,
          if (message.giftIcon.trim().isNotEmpty)
            Chimo.image(message.giftIcon, width: 42, height: 42, fit: BoxFit.contain),
        ],
      ),
    );
    final boxed = message.boxIcon.trim().isEmpty
        ? bubble
        : Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(padding: const EdgeInsets.only(bottom: 6, right: 8), child: bubble),
              Positioned(
                bottom: 0,
                right: 0,
                child: Chimo.image(message.boxIcon, width: 24, height: 24, fit: BoxFit.contain),
              ),
            ],
          );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(child: boxed),
        5.hGap,
        Padding(
          padding: EdgeInsets.only(top: 10),
          child: CMText.text('×').setSpSize(10).setWeight(.w700).setHeight(1),
        ),
        1.hGap,
        CMText.text('${message.giftCount}').setSpSize(24).setWeight(.w700).setFontStyle(.italic),
      ],
    );
  }
}

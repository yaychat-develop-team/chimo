import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

class RoomBarrageCardBody extends StatelessWidget {
  const RoomBarrageCardBody({super.key, required this.host});

  final RoomBarrageHost host;

  @override
  Widget build(BuildContext context) {
    final card = host.message.card;
    if (card == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => host.openLink(card.link),
      child: SizedBox(
        height: 70,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(12),
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            gradient: AppColors.roomCardBanner,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                if (card.cover.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Chimo.image(card.cover, width: 56, height: 56, fit: BoxFit.cover),
                  ),
                if (card.cover.isNotEmpty) 10.hGap,
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CMText.text(card.title).setSpSize(12).setMaxLines(1).setOverflow(.ellipsis),
                      5.vGap,
                      CMText.text(card.content).setSpSize(10).setMaxLines(1).setOverflow(.ellipsis),
                      7.vGap,
                      Row(
                        children: [
                          if (card.label.isNotEmpty)
                            CmWidget(child: CMText.text(card.label).setSpSize(8).setHeight(1))
                                .setSize(height: 14)
                                .setPadding(const EdgeInsets.symmetric(horizontal: 4))
                                .setAlignment(Alignment.center)
                                .setRadius(2)
                                .setBorder(Border.all(color: AppColors.white)),
                          if (card.label.isNotEmpty) 8.hGap,
                          Flexible(
                            child: CMText.text(
                              '${card.count} people',
                            ).setSpSize(10).setMaxLines(1).setOverflow(.ellipsis),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

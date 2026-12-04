import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

/// Lucky Spin 公屏卡片。对齐 joyride `ROOM_TURNTABLE_CHAT`。
class RoomBarrageTurntableBody extends StatelessWidget {
  const RoomBarrageTurntableBody({super.key, required this.host});

  final RoomBarrageHost host;

  @override
  Widget build(BuildContext context) {
    final message = host.message;
    final body = message.turntable;
    if (body == null) return const SizedBox.shrink();
    final title = body.title;
    return CmWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  host.avatar(onTap: host.openSender),
                  8.hGap,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: CMText.text(message.sender)
                                  .setSpSize(11)
                                  .setWeight(.w500)
                                  .setMaxLines(1)
                                  .setOverflow(.ellipsis),
                            ),
                            2.hGap,
                            CmWidget(
                                  child: CMText.text(
                                    'Lucky Spin',
                                  ).setSpSize(9).setWeight(.w400).setColor(const Color(0xFFEF72E6)),
                                )
                                .setPadding(EdgeInsets.symmetric(horizontal: 4.w))
                                .setBackground(const Color(0x33F926FD))
                                .setRadius(3.w)
                                .setBorder(Border.all(width: 0.5, color: const Color(0x4DEF72E6))),
                          ],
                        ),
                        1.vGap,
                        Text.rich(
                          TextSpan(
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                            ),
                            children: [
                              const TextSpan(text: 'Landed on: '),
                              TextSpan(
                                text: title,
                                style: TextStyle(
                                  color: const Color(0xFFFDD301),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              4.vGap,
              CMText.text(
                body.desc,
              ).setSpSize(12).setWeight(.w400).setColor(AppColors.white.withValues(alpha: 0.8)),
            ],
          ),
        )
        .setSize(width: 260.w)
        .setPadding(EdgeInsets.all(10.w))
        .setBackground(const Color(0x33B818AC))
        .setRadius(12.w)
        .setBorder(Border.all(color: const Color(0x5CEF72E6)));
  }
}

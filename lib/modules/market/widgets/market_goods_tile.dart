import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 市集物品卡片头部：物品图标、名称、期数 / 数量。[footer] 由各页面追加价格、时间等。
class MarketGoodsTile extends StatelessWidget {
  const MarketGoodsTile({super.key, required this.itemInfo, this.footer = const []});

  final ItemInfo itemInfo;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CmWidget(
              child: AppImage.image(itemInfo.url, width: 54.w, height: 54.w, fit: BoxFit.contain),
            )
            .setSize(width: 72.w, height: 72.w)
            .setBackground(const Color(0xFF10061A))
            .setRadius(18.w)
            .setAlignment(Alignment.center),
        10.hGap,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CMText.text(itemInfo.name).setSpSize(14).setWeight(.w600),
              4.vGap,
              Row(
                children: [
                  CMText.text('${itemInfo.period} Days').setSpSize(10).setColor(Colors.white54),
                  3.hGap,
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(),
                      color: Color(0x1AFDF652),
                    ),
                    child: CMText.text(
                      '×${itemInfo.count}',
                    ).setSpSize(9).setWeight(.w900).setColor(const Color(0xFFFDF652)),
                  ),
                ],
              ),
              ...footer,
            ],
          ),
        ),
      ],
    );
  }
}

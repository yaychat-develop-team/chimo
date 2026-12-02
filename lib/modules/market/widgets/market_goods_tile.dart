import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/widgets/app_image.dart';

/// 市集物品卡片头部：物品图标、名称、期数 / 数量。[footer] 由各页面追加价格、时间等。
class MarketGoodsTile extends StatelessWidget {
  const MarketGoodsTile({
    super.key,
    required this.itemInfo,
    this.footer = const [],
  });

  final ItemInfo itemInfo;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 72.w,
          height: 72.w,
          decoration: BoxDecoration(
            color: const Color(0xFF10061A),
            borderRadius: BorderRadius.circular(18.w),
          ),
          alignment: Alignment.center,
          child: AppImage.image(
            itemInfo.url,
            width: 54.w,
            height: 54.w,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                itemInfo.name,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4.w),
              Row(
                children: [
                  Text(
                    '${itemInfo.period} Days',
                    style: TextStyle(color: Colors.white54, fontSize: 10.sp),
                  ),
                  SizedBox(width: 3.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(),
                      color: Color(0x1AFDF652),
                    ),
                    child: Text(
                      '×${itemInfo.count}',
                      style: TextStyle(
                        color: const Color(0xFFFDF652),
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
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

import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/cash.pb.dart';
import '../../../../../common/models/server_client/commodity.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

/// 普通礼物 4 列网格。
class RoomGiftCashGrid extends StatelessWidget {
  const RoomGiftCashGrid({
    super.key,
    required this.gifts,
    required this.selected,
    required this.onSelect,
    this.isLocked,
  });

  final List<ItemInfo> gifts;
  final int selected;
  final ValueChanged<int> onSelect;

  /// 爵位锁判断；为空则不显示锁。
  final bool Function(ItemInfo gift)? isLocked;

  @override
  Widget build(BuildContext context) {
    if (gifts.isEmpty) {
      return Center(
        child: CMText.text('No gifts available').setSpSize(14).setColor(AppColors.gray9A9A9A),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      itemCount: gifts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 0,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final gift = gifts[index];
        final on = index == selected;
        final locked = isLocked?.call(gift) ?? false;
        return GestureDetector(
          onTap: () => onSelect(index),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: on ? AppColors.green29EEAA : Colors.transparent,
                width: 1.5,
              ),
              color: on ? AppColors.black2A2A2A.withValues(alpha: 0.55) : null,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Opacity(
                        opacity: locked ? 0.3 : 1,
                        child: Chimo.image(
                          gift.icon,
                          width: 56.w,
                          height: 56.w,
                          fit: BoxFit.contain,
                          error: CMText.text('🎁').setSpSize(28),
                        ),
                      ),
                      4.vGap,
                      Opacity(
                        opacity: locked ? 0.5 : 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: CMText.text(gift.name)
                              .setSpSize(12)
                              .setWeight(.w500)
                              .setMaxLines(1)
                              .setTextAlign(.center)
                              .setOverflow(.ellipsis),
                        ),
                      ),
                      2.vGap,
                      Opacity(
                        opacity: locked ? 0.3 : 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Chimo.image(AppAssets.coin, width: 12, height: 12),
                            3.hGap,
                            CMText.text(
                              '${gift.price}',
                            ).setSpSize(11).setWeight(.w500).setColor(AppColors.gray9A9A9A),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (gift.corner.isNotEmpty)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Chimo.image(gift.corner, height: 20, fit: BoxFit.fitHeight),
                  )
                else if (gift.hasBoxMaxItem())
                  const Positioned(top: 0, right: 0, child: _LuckyTag())
                else if (gift.type == ItemInfo_Type.vip)
                  const Positioned(top: 0, right: 0, child: _VipTag()),
                if (locked)
                  const Positioned(
                    left: 6,
                    top: 6,
                    child: Icon(Icons.lock, color: AppColors.white, size: 12),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LuckyTag extends StatelessWidget {
  const _LuckyTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          bottomLeft: Radius.circular(3),
          topRight: Radius.circular(7),
          bottomRight: Radius.circular(7),
        ),
        gradient: LinearGradient(colors: [Color(0xFFEB436C), Color(0xFFFF5C24)]),
      ),
      alignment: Alignment.center,
      child: CMText.text('Lucky').setSpSize(9).setWeight(.w500),
    );
  }
}

class _VipTag extends StatelessWidget {
  const _VipTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 14,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFFF7E), Color(0xFFFFBD0E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(7),
          topRight: Radius.circular(7),
          bottomLeft: Radius.circular(2),
          bottomRight: Radius.circular(7),
        ),
      ),
      alignment: Alignment.center,
      child: CMText.text('VIP').setSpSize(9).setWeight(.w500).setColor(Color(0xFF7D2729)),
    );
  }
}

/// 互动礼物横滑列表（对齐 Oumi GiftHorizontalPanel）。
class RoomGiftInteractiveList extends StatelessWidget {
  const RoomGiftInteractiveList({
    super.key,
    required this.gifts,
    required this.selected,
    required this.onSelect,
  });

  final List<ItemInfo> gifts;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (gifts.isEmpty) {
      return Center(
        child: CMText.text('No gifts available').setSpSize(14).setColor(AppColors.gray9A9A9A),
      );
    }
    const iconSize = 72.0;
    return Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: 182,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: gifts.length,
          separatorBuilder: (_, _) => 10.hGap,
          itemBuilder: (context, index) {
            final gift = gifts[index];
            final on = index == selected;
            return CmWidget(
                  child: Column(
                    children: [
                      4.vGap,
                      SizedBox(
                        width: iconSize,
                        height: iconSize,
                        child: Chimo.image(
                          gift.icon,
                          width: iconSize,
                          height: iconSize,
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          error: SizedBox(
                            width: iconSize,
                            height: iconSize,
                            child: Center(child: CMText.text('🎁').setSpSize(32)),
                          ),
                        ),
                      ),
                      10.vGap,
                      CMText.text(
                        gift.name,
                      ).setSpSize(15).setMaxLines(1).setTextAlign(.center).setOverflow(.ellipsis),
                      5.vGap,
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: CMText.text(gift.description)
                              .setSpSize(11)
                              .setWeight(.w400)
                              .setColor(AppColors.gray9A9A9A)
                              .setMaxLines(2)
                              .setTextAlign(.center)
                              .setOverflow(.ellipsis),
                        ),
                      ),
                      3.vGap,
                      CMText.text(
                        '${gift.price} Coin/Person',
                      ).setSpSize(11).setMaxLines(1).setOverflow(.ellipsis),
                      10.vGap,
                    ],
                  ),
                )
                .setSize(width: 115, height: 182)
                .setAlignment(Alignment.topCenter)
                .setBackground(
                  on ? AppColors.black2A2A2A.withValues(alpha: 0.55) : Colors.transparent,
                )
                .setRadius(16)
                .setBorder(Border.all(color: on ? AppColors.green29EEAA : Colors.white24, width: 1))
                .setOnTap(() => onSelect(index));
          },
        ),
      ),
    );
  }
}

/// 背包礼物网格。
class RoomGiftBagGrid extends StatelessWidget {
  const RoomGiftBagGrid({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onRetry,
    this.loading = false,
  });

  final List<CommodityItem> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onRetry;
  final bool loading;

  static String validityLabel(CommodityItem item) {
    final days = item.validityPeriod;
    if (days <= 0) return 'Permanent';
    return '${days}d';
  }

  static bool isPrivilegeCard(CommodityItem item) {
    return item.type == CommodityType.BENEFIT_CARD && item.subType > 0;
  }

  @override
  Widget build(BuildContext context) {
    if (loading && items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green29EEAA, strokeWidth: 2.4),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CMText.text('Package is empty').setSpSize(14).setColor(AppColors.gray9A9A9A),
            CmButton(
              CMText.text('Retry').setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
              padding: const EdgeInsets.all(12),
              onTap: onRetry,
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 8,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final on = index == selected;
        final privilege = isPrivilegeCard(item);
        return CmWidget(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chimo.image(
                          item.url,
                          width: 52,
                          height: 52,
                          fit: BoxFit.contain,
                          error: CMText.text('🎁').setSpSize(28),
                        ),
                        4.vGap,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: CMText.text(item.name)
                              .setSpSize(12)
                              .setWeight(.w500)
                              .setMaxLines(privilege ? 2 : 1)
                              .setTextAlign(.center)
                              .setOverflow(.ellipsis),
                        ),
                        if (item.type != CommodityType.GIFT && !privilege) ...[
                          2.vGap,
                          CMText.text(validityLabel(item))
                              .setSpSize(10)
                              .setWeight(.w400)
                              .setColor(AppColors.gray9A9A9A)
                              .setMaxLines(1)
                              .setOverflow(.ellipsis),
                        ],
                      ],
                    ),
                  ),
                  if (item.num > 1 && !privilege)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 16),
                        height: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.green29EEAA,
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        child: CMText.text(
                          '${item.num}',
                        ).setSpSize(10).setWeight(.w700).setColor(AppColors.black),
                      ),
                    ),
                ],
              ),
            )
            .setBackground(on ? AppColors.black2A2A2A.withValues(alpha: 0.55) : Colors.transparent)
            .setRadius(14)
            .setBorder(
              Border.all(color: on ? AppColors.green29EEAA : Colors.transparent, width: 1.5),
            )
            .setOnTap(() => onSelect(index));
      },
    );
  }
}

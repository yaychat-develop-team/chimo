import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/models/server_client/honor.pb.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import '../../../../common/widgets/app_pull_refresh.dart';
import '../../logic/honor_display.dart';

/// Attainable：两列任务卡 + 进度条（对齐设计稿）。
class HonorAttainableGrid extends StatelessWidget {
  const HonorAttainableGrid({super.key, required this.items, required this.onRefresh, this.onTap});

  final List<HonorItem> items;
  final Future<void> Function() onRefresh;
  final ValueChanged<HonorItem>? onTap;

  @override
  Widget build(BuildContext context) {
    return AppPullRefresh.grid(
      onRefresh: onRefresh,
      accentColor: AppColors.green00FEA8,
      padding: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 28.w),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10.w,
        crossAxisSpacing: 10.w,
        childAspectRatio: 166 / 214,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return AttainableCardItem(item: item, onTap: () => onTap?.call(item));
      },
    );
  }
}

class AttainableCardItem extends StatelessWidget {
  const AttainableCardItem({super.key, required this.item, this.onTap});

  final HonorItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final image = item.image.trim().isNotEmpty ? item.image : item.icon;
    final progress = HonorDisplay.progress(item);

    return CmWidget(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: HonorDisplay.heroTag(item, fromTarget: true),
                child: Material(
                  type: MaterialType.transparency,
                  child: Chimo.image(
                    image,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                    fadeIn: Duration.zero,
                    gaplessPlayback: true,
                  ),
                ),
              ),
              8.vGap,
              CMText.text(item.name)
                  .setSpSize(14)
                  .setWeight(.w700)
                  .setHeight(1.2)
                  .setMaxLines(1)
                  .setTextAlign(.center)
                  .setOverflow(.ellipsis),
              6.vGap,
              CmWidget(
                    child: CMText.text(HonorDisplay.rewardTag(item))
                        .setSpSize(10)
                        .setWeight(.w500)
                        .setColor(AppColors.gray9A9A9A)
                        .setHeight(1.2)
                        .setTextAlign(.center),
                  )
                  .setPadding(const EdgeInsets.symmetric(horizontal: 8, vertical: 3))
                  .setBackground(AppColors.white8)
                  .setRadius(20),
              2.vGap,
              Expanded(
                child: CMText.text(item.content)
                    .setSpSize(12)
                    .setWeight(.w400)
                    .setColor(AppColors.gray9A9A9A)
                    .setHeight(1.35)
                    .setMaxLines(2)
                    .setTextAlign(.center)
                    .setOverflow(.ellipsis),
              ),
              Row(
                children: [
                  CMText.text(HonorDisplay.progressText(item))
                      .setSpSize(11)
                      .setWeight(.w500)
                      .setColor(AppColors.gray9A9A9A)
                      .setHeight(1.2)
                      .setTextAlign(.center),
                  4.hGap,
                  Expanded(child: _ProgressBar(value: progress)),
                ],
              ),
            ],
          ),
        )
        .setPadding(const EdgeInsets.fromLTRB(12, 14, 12, 12))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(16)
        .setOnTap(onTap);
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth * value;
        return Container(
          height: 4,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.white12,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: w,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.green00FEA8,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(color: AppColors.green00FEA8.withValues(alpha: 0.35), blurRadius: 4),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

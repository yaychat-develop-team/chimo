import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/user.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/visits_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Me → 访客：谁看过我的资料列表（`GET /user-relation/viewedBy`）。
///
/// UI 对齐设计稿：圆角卡片 + 绿色删除；[VisitsLogic] 由路由 binding 注入。
class VisitsPage extends GetView<VisitsLogic> {
  const VisitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black0F0F0F,
      appBar: const AppNavBar(
        title: 'Visitors',
        titleStyle: TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w700),
      ),
      body: Obx(_buildList),
    );
  }

  Widget _buildList() {
    final items = controller.items.toList();
    final loading = controller.loading.value;
    final error = controller.error.value;

    return AppPullRefresh(
      onRefresh: controller.load,
      accentColor: AppColors.green1CFF8A,
      slivers: [
        if (error != null && items.isEmpty)
          AppEmptyHolder.error(message: error, onRetry: () => controller.load()).asSliver
        else if (items.isEmpty && !loading)
          const AppEmptyHolder.empty(
            message: 'No visitors yet',
            icon: AppAssets.friendsEmpty,
          ).asSliver
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 24.w),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => 10.vGap,
              itemBuilder: (context, index) {
                final item = items[index];
                return _VisitorItem(
                  item: item,
                  onTap: () => controller.open(item),
                  onDelete: () => controller.remove(item),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _VisitorItem extends StatelessWidget {
  const _VisitorItem({required this.item, required this.onTap, required this.onDelete});

  final ViewedByItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String get _timesLabel {
    final n = item.viewCnt <= 0 ? 1 : item.viewCnt;
    return n == 1 ? 'The 1 time' : 'The $n time';
  }

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            children: [
              AppImage.avatar(item.avatar, fallbackAsset: AppAssets.avatarPlace, size: 48.w),
              12.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text(
                      item.nickname.isEmpty ? 'User' : item.nickname,
                    ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                    6.vGap,
                    CMText.text(
                          '${TimeFmt.recentAgo(item.lastViewTimestamp.toInt())} visited you  |  $_timesLabel',
                        )
                        .setSpSize(12)
                        .setWeight(.w400)
                        .setColor(AppColors.white60)
                        .setMaxLines(1)
                        .setOverflow(.ellipsis),
                  ],
                ),
              ),
              8.hGap,
              CmWidget(
                child: Chimo.image(
                  AppAssets.msgDelete,
                  width: 36.w,
                  height: 36.w,
                  color: AppColors.green1CFF8A,
                  fit: BoxFit.contain,
                ),
              ).setOnTap(onDelete),
            ],
          ),
        )
        .setPadding(EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.w))
        .setBackground(AppColors.rgba(255, 255, 255, 0.04))
        .setRadius(12)
        .setOnTap(onTap);
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/gacha.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 我的求购。对齐 joyride `MineBountyPage`。
class MineBountyPage extends StatefulWidget {
  const MineBountyPage({super.key});

  @override
  State<MineBountyPage> createState() => _MineBountyPageState();
}

class _MineBountyPageState extends State<MineBountyPage> {
  final _pager = PagerHelper<WantListingItem>();

  @override
  void initState() {
    super.initState();
    _load(true);
  }

  Future<void> _load(bool init) => _pager.load(
    init,
    fetchData: (page) async {
      final rsp = await ChimoApis.merch.mineWantList(page);
      if (!rsp.ok || rsp.data == null) return null;
      return rsp.data!.items;
    },
    stateChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: const Color(0xFF0A0A14),
      extendBody: true,
      backdrop: Chimo.image(AppAssets.marketGoodsBg, fit: BoxFit.fitWidth),
      appBar: const AppNavBar(
        title: 'My Bounty',
        titleStyle: TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w600),
      ),
      body: Column(
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top + kToolbarHeight),
          Expanded(child: _list()),
        ],
      ),
    );
  }

  Widget _list() {
    return AppPullRefresh.list(
      onRefresh: () => _load(true),
      onLoadMore: () => _load(false),
      hasMore: _pager.hasMore,
      loadingMore: _pager.loadingMore,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 48.w),
      itemCount: _pager.datas.length,
      emptyBuilder: () {
        if (_pager.loading && _pager.datas.isEmpty) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (_pager.datas.isEmpty) {
          return const AppEmptyHolder.empty(message: 'No bounty', icon: AppAssets.friendsEmpty);
        }
        return null;
      },
      itemBuilder: (context, index) {
        final item = _pager.datas[index];
        final expired = item.status == WantListingStatus.EXPIRED;
        final deleted = item.status == WantListingStatus.DELETED;
        final sub = expired || deleted;
        final ms = TimeFmt.toMilliseconds(item.createTime.toInt());
        final dt = DateTime.fromMillisecondsSinceEpoch(ms);
        final dateStr = '${TimeFmt.monthDay(dt)}, ${dt.year}';
        final time = TimeFmt.clock(dt, withSeconds: true);
        return CmWidget(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CMText.text(
                    '$dateStr\n$time',
                  ).setSpSize(12).setColor(Colors.white.withValues(alpha: 0.8)),
                  10.hGap,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: EdgeInsets.only(left: 14.w, right: 14.w, top: 8.w, bottom: 8.w),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(12.w),
                              bottomRight: Radius.circular(12.w),
                              bottomLeft: Radius.circular(12.w),
                            ),
                          ),
                          child: CMText.text(item.content)
                              .setSpSize(14)
                              .setWeight(.w500)
                              .setColor(sub ? Colors.white54 : AppColors.white),
                        ),
                        if (sub)
                          Padding(
                            padding: EdgeInsets.only(top: 6.w),
                            child: CMText.text(
                              expired ? 'This content has expired' : 'Deleted',
                            ).setSpSize(12).setColor(Colors.white.withValues(alpha: 0.8)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            )
            .setPadding(EdgeInsets.only(left: 16.w, right: 16.w, bottom: 28.w))
            .setOnTap(
              sub
                  ? null
                  : () {
                      AppBottomSheet.actions(
                        buildItems: () => [
                          AppSheetAction(
                            label: 'Delete',
                            destructive: true,
                            onTap: () async {
                              Get.back();
                              final rsp = await ChimoApis.merch.publishDelete(item.id.toString());
                              if (rsp.ok) {
                                item.status = WantListingStatus.DELETED;
                                setState(() {});
                              }
                            },
                          ),
                        ],
                      );
                    },
            );
      },
    );
  }
}

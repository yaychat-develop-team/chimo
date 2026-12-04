import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/gacha.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 我的扭蛋奖品。对齐 joyride `MyPrizesPage`。
class MyPrizesPage extends StatefulWidget {
  const MyPrizesPage({super.key});

  @override
  State<MyPrizesPage> createState() => _MyPrizesPageState();
}

class _MyPrizesPageState extends State<MyPrizesPage> {
  final _pager = PagerHelper<GachaRecord>();

  @override
  void initState() {
    super.initState();
    _load(true);
  }

  Future<void> _load(bool init) => _pager.load(
    init,
    fetchData: (page) async {
      final rsp = await ChimoApis.merch.records(page);
      if (!rsp.ok || rsp.data == null) return null;
      return rsp.data!.records;
    },
    stateChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: const Color(0xFF0A0A14),
      appBar: const AppNavBar(
        title: 'My Prizes',
        titleStyle: TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w600),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    return AppPullRefresh.list(
      onRefresh: () => _load(true),
      onLoadMore: () => _load(false),
      hasMore: _pager.hasMore,
      loadingMore: _pager.loadingMore,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      itemCount: _pager.datas.length,
      emptyBuilder: () {
        if (_pager.loading && _pager.datas.isEmpty) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (_pager.datas.isEmpty) {
          return AppEmptyHolder.error(
            message: 'No prizes',
            onRetry: () => _load(true),
            icon: AppAssets.friendsEmpty,
          );
        }
        return null;
      },
      itemBuilder: (context, index) {
        final item = _pager.datas[index];
        return CmWidget(
              child: Row(
                children: [
                  CmWidget(
                        child: AppImage.image(item.url, width: 54.w, height: 54.w),
                      )
                      .setSize(width: 60.w, height: 60.w)
                      .setAlignment(Alignment.center)
                      .setBackground(Colors.black.withValues(alpha: 0.3))
                      .setRadius(12.w),
                  16.hGap,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: CMText.text(item.name)
                                  .setSpSize(14)
                                  .setWeight(.w500)
                                  .setMaxLines(1)
                                  .setOverflow(.ellipsis),
                            ),
                            5.hGap,
                            CmWidget(
                                  child: CMText.text(
                                    item.type.name,
                                  ).setSpSize(11).setColor(Colors.white54),
                                )
                                .setPadding(EdgeInsets.symmetric(horizontal: 8.w, vertical: 1.w))
                                .setBackground(Colors.white10)
                                .setRadius(4.w),
                          ],
                        ),
                        6.vGap,
                        CMText.text(
                          'Won on ${TimeFmt.monthDayYearClock(TimeFmt.toMilliseconds(item.createTime.toInt()))}',
                        ).setSpSize(11).setColor(Colors.white54),
                      ],
                    ),
                  ),
                ],
              ),
            )
            .setPadding(EdgeInsets.all(10.w))
            .setMargin(EdgeInsets.only(left: 16.w, right: 16.w, bottom: 10.w))
            .setBackground(Colors.white.withValues(alpha: 0.08))
            .setRadius(18.w);
      },
    );
  }
}

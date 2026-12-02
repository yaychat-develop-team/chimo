import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/merch/gacha.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/widgets/gender_age_chip.dart';
import 'bounty_edit_page.dart';
import 'mine_bounty_page.dart';

/// 求购墙。对齐 joyride `BountyBoardPage`。
class BountyBoardPage extends StatefulWidget {
  const BountyBoardPage({super.key});

  @override
  State<BountyBoardPage> createState() => _BountyBoardPageState();
}

class _BountyBoardPageState extends State<BountyBoardPage> {
  final _pager = PagerHelper<WantListingItem>();

  @override
  void initState() {
    super.initState();
    _load(true);
  }

  Future<void> _load(bool init) => _pager.load(
    init,
    fetchData: (page) async {
      final rsp = await ChimoApis.merch.wantList(page);
      if (!rsp.ok || rsp.data == null) return null;
      return rsp.data!.items;
    },
    stateChanged: () {
      if (mounted) setState(() {});
    },
  );

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AppScaffold(
      backgroundColor: const Color(0xFF0A0A14),
      extendBody: true,
      backdrop: Chimo.image(AppAssets.marketGoodsBg, fit: BoxFit.fitWidth),
      appBar: AppNavBar(
        title: 'Bounty',
        titleStyle: const TextStyle(
          color: AppColors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        trailing: GestureDetector(
          onTap: () => Get.to(() => const MineBountyPage()),
          child: Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Text(
              'My Bounty',
              style: TextStyle(color: Colors.white54, fontSize: 14.sp),
            ),
          ),
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Column(
            children: [
              SizedBox(
                height: MediaQuery.paddingOf(context).top + kToolbarHeight,
              ),
              Expanded(child: _list()),
            ],
          ),
          Positioned(
            bottom: bottom,
            child: GestureDetector(
              onTap: () async {
                final result = await Get.to(() => const BountyEditPage());
                if (result == true) _load(true);
              },
              child: Container(
                width: 327.w,
                height: 48.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AppImage.providerOf(AppAssets.marketBtn)!,
                    fit: BoxFit.fill,
                  ),
                ),
                child: Text(
                  'Post Bounty',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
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
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 48.w,
      ),
      itemCount: _pager.datas.length,
      emptyBuilder: () {
        if (_pager.loading && _pager.datas.isEmpty) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (_pager.datas.isEmpty) {
          return const AppEmptyHolder.empty(
            message: 'No bounty yet',
            icon: AppAssets.friendsEmpty,
          );
        }
        return null;
      },
      itemBuilder: (context, index) {
        final item = _pager.datas[index];
        final isMine = item.userInfo.id.toInt() == SessionInfo.uid;
        return Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: 20.w,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      AppImage.avatar(item.userInfo.avatar, size: 38.w),
                      if (item.userInfo.online)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00EE75),
                              border: Border.all(
                                color: const Color(0xFF0A0A14),
                              ),
                              borderRadius: BorderRadius.circular(4.w),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.userInfo.nickname,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (item.userInfo.genderKnown) ...[
                              SizedBox(width: 4.w),
                              GenderAgeChip(
                                isMale: item.userInfo.male,
                                age: item.userInfo.age,
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 2.w),
                        Text(
                          '${TimeFmt.recentAgo(item.createTime.toInt())} ago',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isMine && item.userInfo.emUsername.isNotEmpty)
                    GestureDetector(
                      onTap: () => AppJumper.toChat(item.userInfo.emUsername),
                      child: Container(
                        width: 68.w,
                        height: 32.w,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.w),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF41FF), Color(0xFF6922FF)],
                          ),
                        ),
                        child: Text(
                          'Chat',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 10.w),
              Container(
                margin: EdgeInsets.only(left: 50.w),
                padding: EdgeInsets.only(
                  left: 14.w,
                  right: 14.w,
                  top: 8.w,
                  bottom: 8.w,
                ),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(12.w),
                    bottomRight: Radius.circular(12.w),
                    bottomLeft: Radius.circular(12.w),
                  ),
                ),
                child: Text(
                  item.content,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

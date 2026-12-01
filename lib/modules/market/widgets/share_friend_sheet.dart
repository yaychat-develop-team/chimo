import 'package:fixnum/fixnum.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/models/server_client/user.pb.dart';
import '../../../common/state/pager_helper.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import '../../../common/widgets/gender_age_chip.dart';

/// 分享商品给好友。对齐 joyride `ShareFriendDarkPage`（仅 Friends 列表）。
class ShareFriendSheet extends StatefulWidget {
  const ShareFriendSheet(this.gid, {super.key});

  final Int64 gid;

  static Future<void> show(Int64 gid) {
    return AppBottomSheet.show(isScrollControlled: true, child: ShareFriendSheet(gid));
  }

  @override
  State<ShareFriendSheet> createState() => _ShareFriendSheetState();
}

class _ShareFriendSheetState extends State<ShareFriendSheet> {
  final _shared = <String>{};
  final _pager = PagerHelper<User>();

  @override
  void initState() {
    super.initState();
    _load(true);
  }

  Future<void> _load(bool init) => _pager.load(
        init,
        fetchData: (page) async {
          final rsp = await ChimoApis.relation.searchFriends(pageNum: page, pageSize: 20);
          if (!rsp.ok || rsp.data == null) return null;
          return rsp.data!;
        },
        stateChanged: () {
          if (mounted) setState(() {});
        },
      );

  Future<void> _share(User user) async {
    final em = user.emUsername;
    if (em.isEmpty) {
      AppToast.info('Cannot share');
      return;
    }
    AppDialog.blockingProgress();
    final rsp = await ChimoApis.merch.shareMerch(ShareMerchReq(toEmId: em, merchId: widget.gid));
    AppJumper.backIfPossible();
    if (rsp.ok) {
      _shared.add(em);
      AppToast.info('Shared successfully');
      setState(() {});
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Share failed' : rsp.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 600.w,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF030304),
        image: DecorationImage(
          image: AssetImage(AppAssets.marketAlertTopBg),
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.w)),
      ),
      padding: EdgeInsetsDirectional.only(start: 16.w, end: 16.w, top: 20.w),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(width: 28.w),
              const Spacer(),
              Text(
                'Share',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Get.back(),
                child: Chimo.image(AppAssets.marketClose, width: 28, height: 28),
              ),
            ],
          ),
          SizedBox(height: 24.w),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    return AppPullRefresh.list(
      onRefresh: () => _load(true),
      onLoadMore: () => _load(false),
      hasMore: _pager.hasMore,
      loadingMore: _pager.loadingMore,
      itemCount: _pager.datas.length,
      emptyBuilder: () {
        if (_pager.loading && _pager.datas.isEmpty) {
          return const Center(child: CupertinoActivityIndicator());
        }
        if (_pager.datas.isEmpty) {
          return const AppEmptyHolder.empty(message: 'No friends', icon: AppAssets.friendsEmpty);
        }
        return null;
      },
      itemBuilder: (context, index) {
        final user = _pager.datas[index];
        final selected = _shared.contains(user.emUsername);
        return Padding(
          padding: EdgeInsets.only(bottom: 24.w),
          child: Row(
            children: [
              AppImage.avatar(user.avatar, size: 42.w),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            user.nickname,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (user.genderKnown) ...[
                          SizedBox(width: 4.w),
                          GenderAgeChip(isMale: user.male, age: user.age),
                        ],
                      ],
                    ),
                    Text(
                      'ID: ${user.id}',
                      style: TextStyle(color: Colors.white54, fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _share(user),
                child: Container(
                  width: 66.w,
                  height: 32.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white24 : const Color(0xFFFDF652),
                    borderRadius: BorderRadius.circular(16.w),
                  ),
                  child: Text(
                    'Share',
                    style: TextStyle(
                      color: selected ? Colors.white54 : const Color(0xFF111111),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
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

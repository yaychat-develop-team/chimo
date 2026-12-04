import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/commodity.pb.dart';
import '../../../common/models/server_client/user.pb.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';
import '../../chat/logic/chats_list_logic.dart';
import '../../chat/model/conversation_model.dart';
import '../logic/my_frame_logic.dart';
import '../model/commodity_display.dart';
import 'dress_stars.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 装扮赠送：选人 → 确认数量。
Future<void> showDressGiftSheet({required MyFrameLogic logic, required CommodityItem item}) {
  return AppBottomSheet.show<void>(
    isScrollControlled: true,
    child: _DressGiftSheet(logic: logic, item: item),
  );
}

enum _GiftTab { recent, friends }

class _GiftTarget {
  const _GiftTarget({
    required this.uid,
    required this.name,
    required this.avatar,
    required this.isMale,
  });

  final int uid;
  final String name;
  final String avatar;
  final bool isMale;
}

class _DressGiftSheet extends StatefulWidget {
  const _DressGiftSheet({required this.logic, required this.item});

  final MyFrameLogic logic;
  final CommodityItem item;

  @override
  State<_DressGiftSheet> createState() => _DressGiftSheetState();
}

class _DressGiftSheetState extends State<_DressGiftSheet> {
  _GiftTab _tab = _GiftTab.recent;
  var _recent = const <_GiftTarget>[];
  var _friends = const <_GiftTarget>[];
  var _loadingRecent = false;
  var _loadingFriends = false;

  @override
  void initState() {
    super.initState();
    _loadRecent();
    _loadFriends();
  }

  Future<int> _resolveUid(ConversationModel c) async {
    final parsed = c.parsedAppUid;
    if (parsed > 0) return parsed;
    final em = c.emUserName.trim().isNotEmpty ? c.emUserName.trim() : _emFromId(c.id);
    if (em.isEmpty) return 0;
    final asUid = int.tryParse(em);
    if (asUid != null && asUid > 0) return asUid;
    try {
      final res = await ChimoApis.relation.msgUser(em);
      final id = res.data?.id.toInt() ?? 0;
      if (id > 0 && Get.isRegistered<ConversationListLogic>()) {
        Get.find<ConversationListLogic>().rememberPeerAppUid(emUserName: em, appUid: '$id');
      }
      return id;
    } catch (_) {
      return 0;
    }
  }

  String _emFromId(String id) {
    var bare = id.trim();
    if (bare.startsWith('dm_')) bare = bare.substring(3);
    if (bare.startsWith('sys_')) bare = bare.substring(4);
    if (bare.isEmpty || int.tryParse(bare) != null) return '';
    return bare;
  }

  Future<void> _loadRecent() async {
    setState(() => _loadingRecent = true);
    try {
      if (!Get.isRegistered<ConversationListLogic>()) {
        if (!mounted) return;
        setState(() {
          _recent = const [];
          _loadingRecent = false;
        });
        return;
      }
      final chats = Get.find<ConversationListLogic>().visibleConversations
          .where((c) => c.badge != ChatBadgeType.group && !c.isSystem)
          .toList();
      final resolved = await Future.wait(
        chats.map((c) async {
          final uid = await _resolveUid(c);
          if (uid <= 0) return null;
          return _GiftTarget(
            uid: uid,
            name: c.title.trim().isEmpty ? 'User' : c.title.trim(),
            avatar: (c.avatarUrl ?? '').trim(),
            isMale: c.isMale,
          );
        }),
      );
      if (!mounted) return;
      final out = <_GiftTarget>[];
      final seen = <int>{};
      for (final item in resolved) {
        if (item == null || !seen.add(item.uid)) continue;
        out.add(item);
      }
      setState(() {
        _recent = out;
        _loadingRecent = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _recent = const [];
        _loadingRecent = false;
      });
    }
  }

  Future<void> _loadFriends() async {
    setState(() => _loadingFriends = true);
    try {
      final res = await ChimoApis.relation.searchFriends(pageSize: 100);
      if (!mounted) return;
      final out = <_GiftTarget>[];
      for (final user in res.data ?? const <User>[]) {
        if (user.id.toInt() <= 0) continue;
        out.add(
          _GiftTarget(
            uid: user.id.toInt(),
            name: user.nickname.trim().isEmpty ? 'User' : user.nickname.trim(),
            avatar: user.shownAvatar,
            isMale: user.male,
          ),
        );
      }
      setState(() {
        _friends = out;
        _loadingFriends = false;
      });
      if (!res.ok && out.isEmpty) {
        AppToast.error(res.message.isEmpty ? 'Failed to load friends' : res.message);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingFriends = false);
      AppToast.error('Failed to load friends');
    }
  }

  Future<void> _onSend(_GiftTarget target) async {
    final ok = await _showDressGiftConfirm(logic: widget.logic, item: widget.item, target: target);
    if (ok == true && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final loading = _tab == _GiftTab.recent ? _loadingRecent : _loadingFriends;
    final list = _tab == _GiftTab.recent ? _recent : _friends;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF16161E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SizedBox(
        height: 0.68.sh,
        width: double.infinity,
        child: Column(
          children: [
            8.vGap,
            Center(
              child: CmWidget()
                  .setSize(width: 36.w, height: 4.h)
                  .setBackground(AppColors.white20)
                  .setRadius(2),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 8.w, 4.h),
              child: Row(
                children: [
                  32.hGap,
                  Expanded(
                    child: CMText.text(
                      'Send Gift',
                    ).setSpSize(18).setWeight(.w700).setTextAlign(.center),
                  ),
                  CmButton(
                    Icon(Icons.close, color: AppColors.white70, size: 22.w),
                    width: 48,
                    height: 48,
                    onTap: Get.back,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  _tabChip('Recent Chat', _tab == _GiftTab.recent, () {
                    setState(() => _tab = _GiftTab.recent);
                  }),
                  24.hGap,
                  _tabChip('Friends', _tab == _GiftTab.friends, () {
                    setState(() => _tab = _GiftTab.friends);
                  }),
                ],
              ),
            ),
            8.vGap,
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.green00FEA8))
                  : list.isEmpty
                  ? Center(
                      child: CMText.text(
                        _tab == _GiftTab.recent ? 'No recent chats' : 'No friends yet',
                      ).setSpSize(14).setColor(AppColors.white50),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, bottom + 16.h),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => 10.vGap,
                      itemBuilder: (_, i) => _row(list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(String label, bool selected, VoidCallback onTap) {
    return CmWidget(
      child: Column(
        children: [
          CMText.text(label)
              .setSpSize(15)
              .setWeight(selected ? FontWeight.w600 : FontWeight.w400)
              .setColor(selected ? AppColors.white : AppColors.white50),
          6.vGap,
          CmWidget()
              .setSize(width: 28.w, height: 2.h)
              .setBackground(selected ? AppColors.green00FEA8 : Colors.transparent),
        ],
      ),
    ).setOnTap(onTap);
  }

  Widget _row(_GiftTarget target) {
    return CmWidget(
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AppImage.avatar(target.avatar, size: 44.w),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Chimo.image(
                      target.isMale ? AppAssets.genderMan : AppAssets.genderWoman,
                      width: 14.w,
                      height: 14.w,
                    ),
                  ),
                ],
              ),
              10.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text(
                      target.name,
                    ).setSpSize(15).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                    2.vGap,
                    CMText.text('ID: ${target.uid}').setSpSize(12).setColor(AppColors.white50),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _onSend(target),
                child: Container(
                  height: 32.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: CMText.text(
                    'Send',
                  ).setSpSize(13).setWeight(.w700).setColor(AppColors.black),
                ),
              ),
            ],
          ),
        )
        .setPadding(EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h))
        .setBackground(AppColors.white8)
        .setRadius(14.r);
  }
}

Future<bool?> _showDressGiftConfirm({
  required MyFrameLogic logic,
  required CommodityItem item,
  required _GiftTarget target,
}) {
  return AppBottomSheet.show<bool>(
    isScrollControlled: true,
    child: _DressGiftConfirm(logic: logic, item: item, target: target),
  );
}

class _DressGiftConfirm extends StatefulWidget {
  const _DressGiftConfirm({required this.logic, required this.item, required this.target});

  final MyFrameLogic logic;
  final CommodityItem item;
  final _GiftTarget target;

  @override
  State<_DressGiftConfirm> createState() => _DressGiftConfirmState();
}

class _DressGiftConfirmState extends State<_DressGiftConfirm> {
  late int _count;

  @override
  void initState() {
    super.initState();
    _count = 1;
  }

  int get _max => widget.item.num;

  Future<void> _confirm() async {
    final err = await widget.logic.giveTo(
      receiverId: '${widget.target.uid}',
      item: widget.item,
      count: _count,
    );
    if (!mounted) return;
    if (err != null) {
      AppToast.error(err);
      return;
    }
    AppToast.success('Gift sent');
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final item = widget.item;
    final duration = CommodityDisplay.cardDateDesc(item);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF16161E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, bottom + 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CmWidget()
                    .setSize(width: 36.w, height: 4.h)
                    .setBackground(AppColors.white20)
                    .setRadius(2),
              ),
              SizedBox(
                height: 48.h,
                child: Row(
                  children: [
                    40.hGap,
                    Expanded(
                      child: CMText.text(
                        'Confirm Gift',
                      ).setSpSize(18).setWeight(.w700).setTextAlign(.center),
                    ),
                    SizedBox(
                      width: 40.w,
                      child: CmButton(
                        Icon(Icons.close, color: AppColors.white70, size: 22.w),
                        height: 48,
                        onTap: Get.back,
                      ),
                    ),
                  ],
                ),
              ),
              CmWidget(
                child: Row(
                  children: [
                    CmWidget(child: Chimo.image(item.url, fit: BoxFit.contain))
                        .setSize(width: 72.w, height: 72.w)
                        .setRadius(12.r)
                        .setBorder(Border.all(color: AppColors.green00FEA8, width: 1.5)),
                    12.hGap,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CMText.text(
                            item.name,
                          ).setSpSize(16).setWeight(.w700).setMaxLines(1).setOverflow(.ellipsis),
                          6.vGap,
                          Row(
                            children: [
                              DressStars(level: item.level, dense: true),
                              if (duration.isNotEmpty) ...[
                                CMText.text('  |  ').setSpSize(12).setColor(AppColors.white50),
                                Flexible(
                                  child: CMText.text(duration)
                                      .setSpSize(12)
                                      .setColor(AppColors.white50)
                                      .setMaxLines(1)
                                      .setOverflow(.ellipsis),
                                ),
                              ],
                            ],
                          ),
                          6.vGap,
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'TO: ',
                                  style: TextStyle(
                                    color: AppColors.white50,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                TextSpan(
                                  text: widget.target.name,
                                  style: TextStyle(
                                    color: AppColors.green00FEA8,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).setPadding(EdgeInsets.all(12.w)).setBackground(AppColors.white8).setRadius(16.r),
              18.vGap,
              Row(
                children: [
                  CMText.text('Available: ${item.num}').setSpSize(14).setColor(AppColors.white50),
                  const Spacer(),
                  _QtyStepper(
                    count: _count,
                    max: _max,
                    onChanged: (v) => setState(() => _count = v),
                  ),
                ],
              ),
              20.vGap,
              Row(
                children: [
                  Expanded(
                    child:
                        CmWidget(
                              child: CMText.text(
                                'Cancel',
                              ).setSpSize(16).setWeight(.w600).setColor(AppColors.white70),
                            )
                            .setSize(height: 48.h)
                            .setAlignment(Alignment.center)
                            .setBackground(AppColors.white12)
                            .setRadius(24.r)
                            .setOnTap(Get.back),
                  ),
                  12.hGap,
                  Expanded(
                    child: Obx(() {
                      final busy = widget.logic.giving.value;
                      return GestureDetector(
                        onTap: busy ? null : _confirm,
                        child: Container(
                          height: 48.h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          child: busy
                              ? SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.black,
                                  ),
                                )
                              : CMText.text(
                                  'Confirm Send',
                                ).setSpSize(16).setWeight(.w700).setColor(AppColors.black),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 设计图：独立圆形 − / +，中间数字。
class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.count, required this.max, required this.onChanged});

  final int count;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _circleBtn(Icons.remove, count > 1, () => onChanged(count - 1)),
        SizedBox(
          width: 36.w,
          child: CMText.text('$count').setSpSize(16).setWeight(.w700).setTextAlign(.center),
        ),
        _circleBtn(Icons.add, count < max, () => onChanged(count + 1)),
      ],
    );
  }

  Widget _circleBtn(IconData icon, bool enabled, VoidCallback onTap) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 28.w,
        height: 28.w,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.white12),
        alignment: Alignment.center,
        child: Icon(icon, size: 16.w, color: enabled ? AppColors.white : AppColors.white30),
      ),
    );
  }
}

import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../app/chimo_api.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/extensions/wire_view.dart';
import '../../../../../common/models/server_client/heart_link.pb.dart';
import '../../../../../common/theme/app_bottom_sheet.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/app_toast.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../../../common/widgets/gender_age_chip.dart';
import '../../../service/room_service.dart';
import '../logic/heart_link_logic.dart';
import 'heart_link_gs_pool_page.dart';
import 'package:chimo/common/widgets/app_image.dart';
import '../../../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Host Control
abstract final class HeartLinkHostControlSheet {
  static Future<void> show({int initialTab = 0, bool privateRoom = false}) async {
    if (!Get.isRegistered<HeartLinkLogic>()) return;
    await AppBottomSheet.show<void>(
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      child: _HostControlBody(initialTab: initialTab, privateRoom: privateRoom),
    );
  }
}

enum _UserStatus { onMic, inRoom, offRoom }

class _HostControlBody extends StatefulWidget {
  const _HostControlBody({required this.initialTab, required this.privateRoom});

  final int initialTab;
  final bool privateRoom;

  @override
  State<_HostControlBody> createState() => _HostControlBodyState();
}

class _HostControlBodyState extends State<_HostControlBody> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  HeartLinkUserInfoRsp? _data;
  var _loading = true;
  var _showPool = false;
  var _guestSubTab = 0;
  final _selected = <int>{};
  final _invitedAt = <int, DateTime>{};

  HeartLinkLogic get ht => Get.find<HeartLinkLogic>();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initialTab.clamp(0, 1));
    _refresh();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final result = await ChimoApis.heartLink.queryRoomUser(ht.rid);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.ok) _data = result.data;
    });
    if (!result.ok) {
      AppToast.error(result.message.isEmpty ? 'Failed' : result.message);
    }
  }

  Future<void> _invite(int uid) async {
    final result = await ChimoApis.heartLink.inviteGsJoin(rid: ht.rid, uid: uid);
    if (!result.ok) {
      AppToast.error(result.message.isEmpty ? 'Invite failed' : result.message);
      return;
    }
    setState(() => _invitedAt[uid] = DateTime.now());
    AppToast.success('Invited');
  }

  Future<void> _kick(int uid) async {
    final room = RoomService.findOrNull();
    if (room == null) return;
    final err = await room.kickUser(uid: uid, leaveSeconds: 0);
    if (err != null) {
      AppToast.error(err);
      return;
    }
    await _refresh();
  }

  Future<void> _offMic(int uid) async {
    final room = RoomService.findOrNull();
    if (room == null) return;
    final err = await room.grantDownMic(uid);
    if (err != null) {
      AppToast.error(err);
      return;
    }
    await _refresh();
  }

  Future<void> _bringToMic(int uid, int position, int uidOnMic) async {
    final ok = await _showMicReminder();
    if (ok != true) return;
    final room = RoomService.findOrNull();
    if (room == null) return;
    if (uidOnMic > 0 && uidOnMic != uid) {
      final down = await room.grantDownMic(uidOnMic);
      if (down != null) {
        AppToast.error(down);
        return;
      }
    }
    final err = await room.grantOnMic(uid: uid, position: position);
    if (err != null) {
      AppToast.error(err);
      return;
    }
    await _refresh();
  }

  Future<bool?> _showMicReminder() {
    return Get.dialog<bool>(
      Dialog(
        backgroundColor: AppColors.white,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CMText.text(
                'Mic Reminder',
              ).setSpSize(18).setWeight(.w700).setColor(AppColors.black).setTextAlign(.center),
              12.vGap,
              CMText.text(
                'Are you sure you want to bring this user on mic?',
              ).setSpSize(14).setColor(AppColors.gray6E6E6E).setHeight(1.4).setTextAlign(.center),
              22.vGap,
              Row(
                children: [
                  Expanded(
                    child: _Btn(
                      label: 'Cancel',
                      height: 44,
                      fill: AppColors.grayF0F0F0,
                      textColor: AppColors.black,
                      onTap: () => Get.back(result: false),
                    ),
                  ),
                  12.hGap,
                  Expanded(
                    child: _Btn(
                      label: 'Confirm',
                      height: 44,
                      gradient: AppColors.primaryGradient,
                      textColor: AppColors.black1F2518,
                      onTap: () => Get.back(result: true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierColor: AppColors.black.withValues(alpha: 0.55),
    );
  }

  Future<void> _createPrivate() async {
    if (_selected.length != 2) {
      AppToast.info('Select exactly 2 people');
      return;
    }
    final ids = _selected.toList();
    final ok = await ht.createPrivateRoom(ids[0], ids[1]);
    if (ok) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.75;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.black111DE5,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: _showPool
          ? HeartLinkGsPoolPanel(onBack: () => setState(() => _showPool = false))
          : Column(
              children: [
                12.vGap,
                if (widget.privateRoom) _privateHeader() else _tabsHeader(),
                Expanded(
                  child: _loading
                      ? const AppLoading()
                      : widget.privateRoom
                      ? _privateBody()
                      : TabBarView(
                          controller: _tabs,
                          children: [
                            _GuestsPage(
                              data: _data,
                              guestSubTab: _guestSubTab,
                              invitedAt: _invitedAt,
                              onSubTab: (i) => setState(() => _guestSubTab = i),
                              onExpand: () => setState(() => _showPool = true),
                              onInvite: _invite,
                              onKick: _kick,
                              onOffMic: _offMic,
                              onBring: _bringToMic,
                            ),
                            _AudiencePage(
                              data: _data,
                              onKick: _kick,
                              onOffMic: _offMic,
                              onBring: _bringToMic,
                            ),
                          ],
                        ),
                ),
                if (widget.privateRoom) _privateConfirm(),
              ],
            ),
    );
  }

  Widget _tabsHeader() {
    // 对齐 oumi `HtManageUserWidget`：JRTabBar + home_page_tab_indicator。
    return Row(
      children: [
        34.hGap,
        Expanded(
          child: SizedBox(
            height: 44,
            child: TabBar(
              controller: _tabs,
              isScrollable: false,
              labelPadding: const EdgeInsets.symmetric(horizontal: 12),
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.gray9A9A9A,
              labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              unselectedLabelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorWeight: 4,
              dividerColor: AppColors.transparent,
              indicator: BoxDecoration(
                image: DecorationImage(
                  image: AppImage.providerOf(AppAssets.htTabIndicator)!,
                  scale: 3,
                  fit: BoxFit.none,
                  alignment: Alignment.bottomCenter,
                ),
              ),
              tabs: const [
                Tab(text: 'Guests'),
                Tab(text: 'Audience'),
              ],
            ),
          ),
        ),
        CmWidget(
          child: Chimo.image(AppAssets.htRefresh, width: 18, height: 18),
        ).setPadding(const EdgeInsets.only(right: 16)).setOnTap(_refresh),
      ],
    );
  }

  Widget _privateHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Row(
        children: [
          CmButton(
            const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 18),
            width: 48,
            height: 48,
            onTap: () => Get.back(),
          ),
          Expanded(
            child: CMText.text('Heartie Room').setSpSize(16).setWeight(.w700).setTextAlign(.center),
          ),
          48.hGap,
        ],
      ),
    );
  }

  Widget _privateConfirm() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: _Btn(
          label: 'Confirm',
          height: 48,
          gradient: AppColors.primaryGradient,
          textColor: AppColors.black1F2518,
          onTap: _createPrivate,
        ),
      ),
    );
  }

  Widget _privateBody() {
    final data = _data;
    if (data == null) return const SizedBox.shrink();
    final users = <HeartiesInfo>[];
    final seen = <int>{};
    void add(HeartiesInfo info) {
      if (!info.hasUser()) return;
      final id = info.user.id.toInt();
      if (id <= 0 || !seen.add(id)) return;
      users.add(info);
    }

    if (data.hasGsMicUser()) add(data.gsMicUser);
    if (data.hasBossMicUser()) add(data.bossMicUser);
    for (final u in data.roomGs) {
      add(u);
    }
    for (final u in data.roomUser) {
      add(u);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        CMText.text(
          'Pick two users to join and Heartie Relation',
        ).setSpSize(12).setColor(AppColors.gray9A9A9A).setHeight(1.35).setTextAlign(.center),
        12.vGap,
        for (final u in users) _selectRow(u),
      ],
    );
  }

  Widget _selectRow(HeartiesInfo info) {
    final user = info.hasUser() ? info.user : null;
    final uid = user?.id.toInt() ?? 0;
    final nick = user?.nickname.trim() ?? '';
    final name = nick.isEmpty ? 'User' : nick;
    final selected = _selected.contains(uid);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            _selected.remove(uid);
          } else if (_selected.length < 2) {
            _selected.add(uid);
          } else {
            AppToast.info('Select at most 2 people');
          }
        });
      },
      child: Container(
        height: 68,
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: selected
              ? LinearGradient(
                  colors: [
                    AppColors.green00F875.withValues(alpha: 0),
                    AppColors.green00F875.withValues(alpha: 0.12),
                  ],
                )
              : null,
        ),
        child: Row(
          children: [
            Chimo.image(
              user?.avatar ?? '',
              width: 42,
              height: 42,
              circle: true,
              fallbackAsset: AppAssets.avatarPlace,
            ),
            10.hGap,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: CMText.text(
                          name,
                        ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                      ),
                      if (user != null && user.genderKnown) ...[
                        4.hGap,
                        GenderAgeChip(isMale: user.male, age: user.age),
                      ],
                    ],
                  ),
                  4.vGap,
                  CMText.text('ID: $uid').setSpSize(11).setColor(AppColors.gray9A9A9A),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? AppColors.green00F875 : AppColors.white30,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Guests Tab — 对齐 oumi `HtManageGsPage`。
class _GuestsPage extends StatelessWidget {
  const _GuestsPage({
    required this.data,
    required this.guestSubTab,
    required this.invitedAt,
    required this.onSubTab,
    required this.onExpand,
    required this.onInvite,
    required this.onKick,
    required this.onOffMic,
    required this.onBring,
  });

  final HeartLinkUserInfoRsp? data;
  final int guestSubTab;
  final Map<int, DateTime> invitedAt;
  final ValueChanged<int> onSubTab;
  final VoidCallback onExpand;
  final Future<void> Function(int uid) onInvite;
  final Future<void> Function(int uid) onKick;
  final Future<void> Function(int uid) onOffMic;
  final Future<void> Function(int uid, int position, int uidOnMic) onBring;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final list = d == null ? const <HeartiesInfo>[] : (guestSubTab == 0 ? d.roomGs : d.offRoomGs);
    final onMicUid = d != null && d.hasGsMicUser() ? d.gsMicUser.user.id.toInt() : 0;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: _ExpandPoolBtn(onTap: onExpand),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: CMText.text('Current On Mic').setSpSize(14).setWeight(.w600),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: _GreenBorderCard(
              child: d != null && d.hasGsMicUser()
                  ? _UserItem(
                      info: d.gsMicUser,
                      status: _UserStatus.onMic,
                      position: 1,
                      uidOnMic: onMicUid,
                      invitedAt: invitedAt,
                      embedded: true,
                      onInvite: onInvite,
                      onKick: onKick,
                      onOffMic: onOffMic,
                      onBring: onBring,
                    )
                  : const _EmptyOnMic(),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
            child: Center(
              child: _GuestSwitch(index: guestSubTab, onChanged: onSubTab),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final info = list[index];
            return _UserItem(
              info: info,
              status: guestSubTab == 0 ? _UserStatus.inRoom : _UserStatus.offRoom,
              position: 1,
              uidOnMic: onMicUid,
              invitedAt: invitedAt,
              onInvite: onInvite,
              onKick: onKick,
              onOffMic: onOffMic,
              onBring: onBring,
            );
          }, childCount: list.length),
        ),
        SliverToBoxAdapter(child: 24.vGap),
      ],
    );
  }
}

/// Audience Tab — 对齐 oumi `HtManageBossPage`（无 Expand）。
class _AudiencePage extends StatelessWidget {
  const _AudiencePage({
    required this.data,
    required this.onKick,
    required this.onOffMic,
    required this.onBring,
  });

  final HeartLinkUserInfoRsp? data;
  final Future<void> Function(int uid) onKick;
  final Future<void> Function(int uid) onOffMic;
  final Future<void> Function(int uid, int position, int uidOnMic) onBring;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final onMicUid = d != null && d.hasBossMicUser() ? d.bossMicUser.user.id.toInt() : 0;
    final offMic = d?.roomUser ?? const <HeartiesInfo>[];
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: CMText.text('Current On Mic').setSpSize(14).setWeight(.w600),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: _GreenBorderCard(
              child: d != null && d.hasBossMicUser()
                  ? _UserItem(
                      info: d.bossMicUser,
                      status: _UserStatus.onMic,
                      position: 2,
                      uidOnMic: onMicUid,
                      invitedAt: const {},
                      embedded: true,
                      onInvite: (_) async {},
                      onKick: onKick,
                      onOffMic: onOffMic,
                      onBring: onBring,
                    )
                  : const _EmptyOnMic(),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: ColoredBox(color: AppColors.black0F0F0F, child: 10.vGap),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: CMText.text('Off Mic').setSpSize(14).setWeight(.w600),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            return _UserItem(
              info: offMic[index],
              status: _UserStatus.inRoom,
              position: 2,
              uidOnMic: onMicUid,
              invitedAt: const {},
              onInvite: (_) async {},
              onKick: onKick,
              onOffMic: onOffMic,
              onBring: onBring,
            );
          }, childCount: offMic.length),
        ),
        SliverToBoxAdapter(child: 24.vGap),
      ],
    );
  }
}

class _ExpandPoolBtn extends StatelessWidget {
  const _ExpandPoolBtn({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmButton(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add, size: 24, color: AppColors.white, fontWeight: .bold),
          // 4.hGap,
          CMText.text('Expand my guest pool').setSpSize(14).setWeight(.w500),
        ],
      ),
      height: 42,
      background: AppColors.white.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
    );
  }
}

class _GreenBorderCard extends StatelessWidget {
  const _GreenBorderCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.green00F875.withValues(alpha: 0.75), width: 1),
        gradient: LinearGradient(
          colors: [
            AppColors.green00F875.withValues(alpha: 0.10),
            AppColors.green00F875.withValues(alpha: 0.04),
          ],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _EmptyOnMic extends StatelessWidget {
  const _EmptyOnMic();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78,
      child: Row(
        children: [
          12.hGap,
          Chimo.image(AppAssets.roomSeatEmpty, width: 48, height: 48, color: Colors.white),
          10.hGap,
          CMText.text('No Guests').setSpSize(14).setColor(AppColors.gray9A9A9A),
        ],
      ),
    );
  }
}

class _GuestSwitch extends StatelessWidget {
  const _GuestSwitch({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return CmWidget(child: Row(children: [_item('In-Room Guests', 0), _item('Off-Room Guests', 1)]))
        .setSize(width: 304, height: 42)
        .setPadding(const EdgeInsets.all(3))
        .setBackground(AppColors.rgba(236, 237, 255, 0.04))
        .setRadius(21);
  }

  Widget _item(String label, int i) {
    final active = index == i;
    return Expanded(
      child:
          CmWidget(
                child: CMText.text(label)
                    .setSpSize(12)
                    .setWeight(.w600)
                    .setColor(active ? AppColors.white : AppColors.gray9A9A9A),
              )
              .setAlignment(Alignment.center)
              .setBackground(active ? AppColors.rgba(255, 255, 255, 0.16) : AppColors.transparent)
              .setRadius(18)
              .setOnTap(() => onChanged(i)),
    );
  }
}

/// 对齐 oumi `HtManageUserItem`。
class _UserItem extends StatelessWidget {
  const _UserItem({
    required this.info,
    required this.status,
    required this.position,
    required this.uidOnMic,
    required this.invitedAt,
    required this.onInvite,
    required this.onKick,
    required this.onOffMic,
    required this.onBring,
    this.embedded = false,
  });

  final HeartiesInfo info;
  final _UserStatus status;
  final int position;
  final int uidOnMic;
  final Map<int, DateTime> invitedAt;
  final bool embedded;
  final Future<void> Function(int uid) onInvite;
  final Future<void> Function(int uid) onKick;
  final Future<void> Function(int uid) onOffMic;
  final Future<void> Function(int uid, int position, int uidOnMic) onBring;

  @override
  Widget build(BuildContext context) {
    final user = info.hasUser() ? info.user : null;
    final uid = user?.id.toInt() ?? 0;
    final nick = user?.nickname.trim() ?? '';
    final name = nick.isEmpty ? 'User' : nick;
    final invited = invitedAt.containsKey(uid);
    return Container(
      height: 118,
      margin: embedded ? EdgeInsets.zero : const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.fromLTRB(12, 15, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: embedded ? null : AppColors.black1C1C1E,
        gradient: embedded
            ? LinearGradient(
                colors: [
                  AppColors.green00F875.withValues(alpha: 0.10),
                  AppColors.green00F875.withValues(alpha: 0.04),
                ],
              )
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Chimo.image(
                user?.avatar ?? '',
                width: 48,
                height: 48,
                circle: true,
                fallbackAsset: AppAssets.avatarPlace,
              ),
              10.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: CMText.text(
                            name,
                          ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                        ),
                        if (user != null && user.genderKnown) ...[
                          4.hGap,
                          GenderAgeChip(isMale: user.male, age: user.age),
                        ],
                        if (user != null && (user.vipSmallIcon ?? '').isNotEmpty) ...[
                          4.hGap,
                          Chimo.image(user.vipSmallIcon!, width: 18, height: 18),
                        ],
                      ],
                    ),
                    4.vGap,
                    CMText.text(_statusLine(uid, invited))
                        .setSpSize(12)
                        .setColor(
                          status == _UserStatus.offRoom && (user?.online ?? false)
                              ? AppColors.green00F875
                              : AppColors.gray9A9A9A,
                        ),
                  ],
                ),
              ),
            ],
          ),
          10.vGap,
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.green00F875.withValues(alpha: 0.05),
                  AppColors.green00F875.withValues(alpha: 0.18),
                  AppColors.green00F875.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),
          6.vGap,
          _actions(uid, invited),
        ],
      ),
    );
  }

  String _statusLine(int uid, bool invited) {
    switch (status) {
      case _UserStatus.onMic:
      case _UserStatus.inRoom:
        return 'Time in room: ${_formatJoin(info.joinTime.toInt())}';
      case _UserStatus.offRoom:
        if (invited) {
          final at = invitedAt[uid];
          final mins = at == null ? 0 : DateTime.now().difference(at).inMinutes;
          return 'Reply pending ($mins mins)';
        }
        if (info.hasUser() && info.user.online) return 'Online';
        return 'Offline';
    }
  }

  String _formatJoin(int joinTime) {
    if (joinTime <= 0) return '0min';
    final sec = DateTime.now().millisecondsSinceEpoch ~/ 1000 - joinTime;
    if (sec <= 0) return '0min';
    final h = sec ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}min';
    return '${m}min';
  }

  Widget _actions(int uid, bool invited) {
    switch (status) {
      case _UserStatus.onMic:
        return Row(
          children: [
            Expanded(
              child: _Btn(
                label: 'Dismiss',
                height: 28,
                fill: AppColors.black2A2A2A,
                textColor: AppColors.green00F875,
                onTap: () => onKick(uid),
              ),
            ),
            10.hGap,
            Expanded(
              child: _Btn(
                label: 'Turn off mic',
                height: 28,
                fill: AppColors.black2A2A2A,
                textColor: AppColors.white,
                onTap: () => onOffMic(uid),
              ),
            ),
          ],
        );
      case _UserStatus.inRoom:
        return Row(
          children: [
            Expanded(
              child: _Btn(
                label: 'Dismiss',
                height: 28,
                fill: AppColors.black2A2A2A,
                textColor: AppColors.green00F875,
                onTap: () => onKick(uid),
              ),
            ),
            10.hGap,
            Expanded(
              child: _Btn(
                label: 'Bring to Mic',
                height: 28,
                gradient: AppColors.primaryGradient,
                textColor: AppColors.black1F2518,
                onTap: () => onBring(uid, position, uidOnMic),
              ),
            ),
          ],
        );
      case _UserStatus.offRoom:
        if (invited) {
          return Align(
            alignment: Alignment.centerRight,
            child: Opacity(
              opacity: 0.7,
              child: _Btn(
                label: 'Invited',
                height: 28,
                width: 90,
                fill: AppColors.transparent,
                textColor: AppColors.green00F875,
                border: AppColors.green00F875,
                onTap: () {},
              ),
            ),
          );
        }
        return Align(
          alignment: Alignment.centerRight,
          child: _Btn(
            label: 'Invite',
            height: 28,
            width: 90,
            gradient: AppColors.primaryGradient,
            textColor: AppColors.black1F2518,
            onTap: () => onInvite(uid),
          ),
        );
    }
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.onTap,
    this.height = 44,
    this.width,
    this.fill,
    this.gradient,
    this.textColor = AppColors.white,
    this.border,
  });

  final String label;
  final VoidCallback onTap;
  final double height;
  final double? width;
  final Color? fill;
  final Gradient? gradient;
  final Color textColor;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return CmButton(
      CMText.text(label).setSpSize(11).setWeight(.w600).setColor(textColor),
      width: width,
      height: height,
      background: fill,
      gradient: gradient,
      borderRadius: BorderRadius.circular(height.w / 2),
      border: border == null ? null : Border.all(color: border!),
      onTap: onTap,
    );
  }
}

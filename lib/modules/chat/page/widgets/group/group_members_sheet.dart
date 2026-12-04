import 'dart:async';

import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../app/app_jumper.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../logic/group_members_logic.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/app_input.dart';
import '../../../../../common/extensions/wire_view.dart';
import '../../../../../common/models/server_client/user.pb.dart';
import '../../../../../common/theme/app_bottom_sheet.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 群成员底部弹层，支持昵称搜索（接口驱动）。
class GroupMembersSheet extends StatefulWidget {
  const GroupMembersSheet({super.key, required this.groupId, this.onMemberTap});

  final String groupId;
  final ValueChanged<User>? onMemberTap;

  /// 打开成员弹层。不需要 BuildContext：弹层走 [AppBottomSheet]，内部用 GetX。
  static Future<void> open({required String groupId, ValueChanged<User>? onMemberTap}) {
    return AppBottomSheet.show<void>(
      isScrollControlled: true,
      child: GroupMembersSheet(groupId: groupId, onMemberTap: onMemberTap),
    );
  }

  @override
  State<GroupMembersSheet> createState() => _GroupMembersSheetState();
}

class _GroupMembersSheetState extends State<GroupMembersSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  late final String _tag;
  late final GroupMembersLogic logic;

  List<User> get _members => logic.members;
  bool get _loading => logic.loading.value;
  String? get _error => logic.error.value;
  bool get _needsLogin => logic.needsLogin.value;
  String get _query => logic.query.value;

  @override
  void initState() {
    super.initState();
    _tag = 'group-members-$hashCode';
    logic = Get.put(GroupMembersLogic(groupId: widget.groupId), tag: _tag);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    Get.delete<GroupMembersLogic>(tag: _tag);
    super.dispose();
  }

  void _onQueryChanged(String value) {
    logic.query.value = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), () {
      logic.load(searchKey: value.trim());
    });
  }

  void _goLogin() {
    AppJumper.back();
    AppJumper.toLoginAndClear();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.72;

    // isScrollControlled 弹层会铺满屏幕；仅用 Align 仍会点到透明顶部
    // 并挡住遮罩关闭 — 点击空白区域关闭。
    return Obx(
      () => SizedBox.expand(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => AppJumper.maybeBack(),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: SizedBox(
                height: height,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.black1C1C1E,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      18.vGap,
                      CMText.text(
                        'Group Members',
                      ).setSpSize(18).setWeight(.w700).setTextAlign(.center),
                      14.vGap,
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child:
                            CmWidget(
                                  child: Row(
                                    children: [
                                      Chimo.image(
                                        AppAssets.msgSearch,
                                        width: 18,
                                        height: 18,
                                        color: AppColors.gray6E6E6E,
                                        fit: BoxFit.contain,
                                      ),
                                      10.hGap,
                                      Expanded(
                                        child: TextField(
                                          controller: _searchController,
                                          onChanged: _onQueryChanged,
                                          style: const TextStyle(
                                            color: AppColors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          cursorColor: AppColors.green1BBA77,
                                          decoration: const AppInputDecoration(
                                            isDense: true,
                                            hintText: 'Enter a nickname to search',
                                            hintStyle: TextStyle(
                                              color: AppColors.gray6E6E6E,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                .setSize(height: 44)
                                .setPadding(const EdgeInsets.symmetric(horizontal: 14))
                                .setBackground(AppColors.black2A2A2A)
                                .setRadius(22),
                      ),
                      8.vGap,
                      Expanded(child: _buildBody(bottom)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(double bottom) {
    if (_loading) {
      return const Center(
        child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CMText.text(
                _error!,
              ).setSpSize(14).setColor(AppColors.gray6E6E6E).setTextAlign(.center),
              16.vGap,
              if (_needsLogin)
                CmButton(
                  CMText.text(
                    'Log in',
                  ).setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
                  padding: const EdgeInsets.all(12),
                  onTap: _goLogin,
                )
              else
                CmButton(
                  CMText.text('Retry').setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
                  padding: const EdgeInsets.all(12),
                  onTap: () => logic.load(searchKey: _query.trim()),
                ),
            ],
          ),
        ),
      );
    }
    if (_members.isEmpty) {
      return Center(
        child: CMText.text(
          _query.trim().isEmpty ? 'No members' : 'No members found',
        ).setSpSize(14).setColor(AppColors.gray6E6E6E),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
      itemCount: _members.length,
      separatorBuilder: (_, _) => 18.vGap,
      itemBuilder: (context, index) {
        final member = _members[index];
        return _MemberRow(
          member: member,
          onTap: widget.onMemberTap == null ? null : () => widget.onMemberTap!(member),
        );
      },
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, this.onTap});

  final User member;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Row(
        children: [
          ClipOval(
            child: Chimo.image(
              member.avatar,
              fallbackAsset: AppAssets.avatarPlace,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              fadeIn: Duration.zero,
            ),
          ),
          12.hGap,
          Flexible(
            child: CMText.text(
              member.nickname,
            ).setSpSize(16).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
          ),
          if (member.genderKnown) ...[
            8.hGap,
            Chimo.image(
              member.male ? AppAssets.genderMan : AppAssets.genderWoman,
              width: 18,
              height: 18,
            ),
          ],
        ],
      ),
    ).setOnTap(onTap);
  }
}

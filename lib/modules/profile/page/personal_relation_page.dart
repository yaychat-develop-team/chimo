import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/relation_style.dart';
import '../../../common/models/server_client/user_realtion.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/utils/text_fmt.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_scaffold.dart';

/// 关系详情页。对齐 joyride 现行 `PersonalRelationPageV2`（勿用已废弃的 V1）。
class PersonalRelationPage extends StatefulWidget {
  const PersonalRelationPage({super.key, required this.uid, this.relationsRsp});

  final int uid;
  final UserRelationsRsp? relationsRsp;

  static Future<void> open(int uid, {UserRelationsRsp? relationsRsp}) {
    return Get.to(() => PersonalRelationPage(uid: uid, relationsRsp: relationsRsp)) ??
        Future.value();
  }

  @override
  State<PersonalRelationPage> createState() => _PersonalRelationPageState();
}

class _PersonalRelationPageState extends State<PersonalRelationPage> {
  bool get _isMine => widget.uid > 0 && widget.uid == SessionInfo.uid;

  final _beloved = <Relation>[];
  final _relations = <Relation>[];
  final _hearties = <Relation>[];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    final seed = widget.relationsRsp;
    if (seed != null) {
      _apply(seed);
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final rsp = await ChimoApis.relation.relations(widget.uid);
    if (!mounted) return;
    if (rsp.ok && rsp.data != null) _apply(rsp.data!);
    setState(() => _loading = false);
  }

  void _apply(UserRelationsRsp rsp) {
    _beloved.clear();
    _relations.clear();
    _hearties.clear();
    for (final group in rsp.relationGroups) {
      final id = group.groupId.toInt();
      if (id == 1) {
        for (final r in group.relations) {
          if (r.isBeloved) {
            _beloved.add(r);
          } else {
            _relations.add(r);
          }
        }
      } else if (id == 2) {
        _hearties.addAll(group.relations);
      }
    }
  }

  Future<void> _toggleHidden(Relation relation) async {
    final hidden = relation.hidden == 1;
    final ok = await AppDialog.show(
      title: hidden ? 'Make Relationship Public' : 'Hide Relationship',
      content: hidden
          ? 'Make this relationship public? Everyone will see it.'
          : 'Hide this relationship? Only you will see it.',
      confirmLabel: 'Confirm',
      cancelLabel: 'Cancel',
      buttons: DialogLoyoutStyle.vertical,
    );
    if (ok != true) return;
    final target = hidden ? 0 : 1;
    final rsp = await ChimoApis.relation.updateRelation(
      relationId: relation.id.toInt(),
      hidden: target,
    );
    if (!mounted) return;
    if (rsp.ok) {
      relation.hidden = target;
      setState(() {});
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Failed' : rsp.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black0F0F0F,
      appBar: const AppNavBar(
        title: 'Relationship',
        titleStyle: TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w600),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.white))
          : SingleChildScrollView(
              child: Column(
                children: [
                  _belovedList(),
                  _relationGrid(_relations, mineExtra: true),
                  if (_hearties.isNotEmpty) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(start: 16.w, bottom: 12.w),
                        child: Text(
                          'My hearties',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    _relationGrid(_hearties, mineExtra: false),
                  ],
                  SizedBox(height: 40.w),
                ],
              ),
            ),
    );
  }

  Widget _belovedList() {
    if (_beloved.isEmpty && !_isMine) return const SizedBox.shrink();
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(bottom: 17.w),
      itemCount: max(_beloved.length, 1),
      separatorBuilder: (_, _) => SizedBox(height: 4.w),
      itemBuilder: (context, index) {
        if (_beloved.isEmpty) return _belovedItem(null);
        return _belovedItem(_beloved[index]);
      },
    );
  }

  Widget _belovedItem(Relation? relation) {
    final fromAvatar = relation?.fromUser.avatar.trim().isNotEmpty == true
        ? relation!.fromUser.avatar
        : (SessionInfo.currentUser?.avatar ?? '');
    final fromName = _clip(
      relation?.fromUser.nickname.trim().isNotEmpty == true
          ? relation!.fromUser.nickname
          : (SessionInfo.currentUser?.nickname ?? ''),
      8,
    );
    final toAvatar = relation?.toUser.avatar.trim() ?? '';
    final toName = relation == null ? 'Fate' : _clip(relation.toUser.nickname, 8);

    return Stack(
      alignment: AlignmentDirectional.center,
      children: [
        Container(
          width: 375.w,
          height: 221.w,
          decoration: const BoxDecoration(
            image: DecorationImage(image: AssetImage(AppAssets.relationBelovedBg), fit: BoxFit.fill),
          ),
          alignment: AlignmentDirectional.topCenter,
          child: Column(
            children: [
              SizedBox(height: 53.w),
              SizedBox(
                height: 20.w,
                child: relation == null
                    ? const SizedBox.shrink()
                    : Row(
                        children: [
                          const Spacer(),
                          Text(
                            'LV.${relation.level} ${relation.name}',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: _isMine
                                ? Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.only(end: 20.w),
                                      child: _visibleBtn(relation, big: false),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
              ),
              const Spacer(),
              if (relation != null)
                Container(
                  margin: EdgeInsetsDirectional.only(bottom: 28.w),
                  padding: EdgeInsetsDirectional.symmetric(horizontal: 25.w),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0x0026014D), Color(0xFF5902B3), Color(0x0026014D)],
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                      children: [
                        const TextSpan(text: '· So far '),
                        TextSpan(
                          text: '${relation.daysTogether}',
                          style: const TextStyle(color: Color(0xFFC59DFA)),
                        ),
                        const TextSpan(text: ' days ·'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              else if (_isMine)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: 64.w, end: 64.w, bottom: 25.w),
                  child: Text(
                    'Find your Beloved to unlock intimacy and your couple home',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                  ),
                ),
            ],
          ),
        ),
        PositionedDirectional(
          top: 49.w,
          child: Stack(
            alignment: AlignmentDirectional.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Chimo.image(AppAssets.relationLinkStart, width: 64, height: 19),
                  SizedBox(width: 55.w),
                  Chimo.image(AppAssets.relationLinkEnd, width: 64, height: 19),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _belovedUser(avatar: fromAvatar, name: fromName, faded: false),
                  SizedBox(width: 12.w),
                  _belovedNest(relation),
                  SizedBox(width: 12.w),
                  _belovedUser(
                    avatar: toAvatar,
                    name: toName,
                    faded: relation == null,
                    placeholder: relation == null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _belovedUser({
    required String avatar,
    required String name,
    required bool faded,
    bool placeholder = false,
  }) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (placeholder)
            Chimo.image(AppAssets.relationEmptyAvatar, width: 58, height: 58)
          else
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: AppImage.avatar(avatar, size: 58.w),
            ),
          Padding(
            padding: EdgeInsets.only(top: 4.w),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 58.w),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: faded ? Colors.white54 : AppColors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _belovedNest(Relation? relation) {
    return Stack(
      alignment: AlignmentDirectional.center,
      clipBehavior: Clip.none,
      children: [
        SizedBox(width: 128.w, height: 128.w),
        PositionedDirectional(
          start: -2.w,
          end: -2.w,
          top: -2.w,
          bottom: -2.w,
          child: relation != null && relation.hasLoveHouse()
              ? GestureDetector(
                  onTap: () {
                    final link = relation.jumpLink.trim();
                    if (link.isNotEmpty) AppJumper.toWeb(url: link);
                  },
                  child: AppImage.image(
                    relation.loveHouse.icon,
                    width: 132.w,
                    height: 132.w,
                    fit: BoxFit.contain,
                  ),
                )
              : Chimo.image(AppAssets.relationWoodNest, width: 132, height: 132),
        ),
        if (relation == null)
          Chimo.image(AppAssets.lockIcon, width: 36, height: 36),
      ],
    );
  }

  Widget _relationGrid(List<Relation> list, {required bool mineExtra}) {
    if (list.isEmpty) return const SizedBox.shrink();
    final ratio = 109 / (_isMine && mineExtra ? 200 : 172);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(start: 12.w, end: 12.w, bottom: 20.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12.w,
        crossAxisSpacing: 12.w,
        childAspectRatio: ratio,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) => _relationItem(list[index], showVisible: mineExtra),
    );
  }

  Widget _relationItem(Relation relation, {required bool showVisible}) {
    return Stack(
      alignment: AlignmentDirectional.topCenter,
      children: [
        Column(
          children: [
            SizedBox(height: 36.w),
            Container(
              width: 109.w,
              height: 136.w,
              decoration: BoxDecoration(
                image: DecorationImage(image: AssetImage(relation.bigBgAsset), fit: BoxFit.fill),
              ),
              child: Column(
                children: [
                  SizedBox(height: 44.w),
                  Text(
                    _clip(relation.toUser.nickname, 10),
                    maxLines: 1,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!relation.isHearties) ...[
                    SizedBox(height: 4.w),
                    Container(
                      padding: EdgeInsetsDirectional.symmetric(horizontal: 10.w, vertical: 1.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.w),
                        gradient: LinearGradient(colors: relation.gradientColors),
                      ),
                      child: Text(
                        'Lv.${relation.level}',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 6.w),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Points ',
                          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                        ),
                        Text(
                          TextFmt.compact(relation.heartValue.toInt()).toUpperCase(),
                          style: TextStyle(
                            color: relation.textColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.w),
                    Text(
                      '${relation.daysTogether} Days',
                      style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                    ),
                  ],
                ],
              ),
            ),
            if (_isMine && showVisible && !relation.isHearties)
              Padding(
                padding: EdgeInsetsDirectional.only(top: 4.w),
                child: _visibleBtn(relation, big: true),
              ),
          ],
        ),
        GestureDetector(
          onTap: () {
            final link = relation.jumpLink.trim();
            if (link.isNotEmpty) AppJumper.toWeb(url: link);
          },
          child: Stack(
            alignment: AlignmentDirectional.center,
            children: [
              AppImage.avatar(relation.toUser.avatar, size: 60.w),
              Chimo.image(relation.iconAsset, height: 78, fit: BoxFit.fitHeight),
            ],
          ),
        ),
      ],
    );
  }

  Widget _visibleBtn(Relation relation, {required bool big}) {
    final hidden = relation.hidden == 1;
    final h = big ? 24.w : 20.w;
    final w = big ? 97.w : 66.w;
    final bg = big ? Colors.white10 : Colors.black54;
    var textColor = big ? Colors.white : const Color(0xFF00FEA8);
    if (hidden) textColor = big ? Colors.white38 : Colors.white;
    return GestureDetector(
      onTap: () => _toggleHidden(relation),
      child: Container(
        width: w,
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(h / 2),
          color: bg,
          border: Border.all(color: Colors.white54, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chimo.image(
              hidden ? AppAssets.relationHidden : AppAssets.relationVisible,
              width: 14,
              color: textColor,
            ),
            SizedBox(width: 2.w),
            Text(
              hidden ? 'Hidden' : 'Visible',
              style: TextStyle(
                color: textColor,
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _clip(String text, int max) {
    final t = text.trim();
    if (t.length <= max) return t;
    return t.substring(0, max);
  }
}

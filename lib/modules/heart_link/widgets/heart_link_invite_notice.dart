import 'dart:async';

import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/heart_link.pb.dart';
import '../../../common/models/server_client/rtc.pbenum.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_global_notice.dart';
import 'package:chimo/common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Heart Link 全局邀请 / 上线浮层。对齐 oumi `HeartLinkInvite*Dialog` + `ht_info_bg`。
abstract final class HeartLinkInviteNotice {
  static int _lastGsRid = 0;
  static int _lastGsAtMs = 0;
  static int _lastUserRid = 0;
  static int _lastUserAtMs = 0;

  static const inviteBtnGradient = LinearGradient(
    colors: [AppColors.pinkFC5CC6, Color(0xFFFC475F)],
  );

  static bool isExpired(HeartLinkInfo info) {
    final expired = info.expiredTime.toInt();
    if (expired <= 0) return false;
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiredSec = expired > 100000000000 ? expired ~/ 1000 : expired;
    return nowSec > expiredSec;
  }

  static bool _dedupe({required int rid, required bool forGs}) {
    if (rid <= 0) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (forGs) {
      if (rid == _lastGsRid && now - _lastGsAtMs < 2500) return true;
      _lastGsRid = rid;
      _lastGsAtMs = now;
      return false;
    }
    if (rid == _lastUserRid && now - _lastUserAtMs < 2500) return true;
    _lastUserRid = rid;
    _lastUserAtMs = now;
    return false;
  }

  static Future<void> showUserInvite(HeartLinkInfo info) {
    if (isExpired(info)) {
      AppToast.info('This invitation has expired');
      return Future.value();
    }
    if (_dedupe(rid: info.rid.toInt(), forGs: false)) return Future.value();
    return AppGlobalNotice.show(
      widget: _UserInviteCard(info: info),
      level: AppGlobalNotice.heartLinkInviteLevel,
      durationSeconds: 5,
      dismissOnBarrier: false,
    );
  }

  static Future<void> showGsInvite(HeartLinkInfo info) {
    if (isExpired(info)) {
      AppToast.info('This invitation has expired');
      return Future.value();
    }
    if (_dedupe(rid: info.rid.toInt(), forGs: true)) return Future.value();
    return AppGlobalNotice.show(
      widget: _GsInviteCard(info: info),
      level: AppGlobalNotice.heartLinkInviteLevel,
      durationSeconds: 10,
      dismissOnBarrier: true,
    );
  }

  static Future<void> showOnline(HeartLinkInfo info) {
    return AppGlobalNotice.show(
      widget: _OnlineCard(info: info),
      level: AppGlobalNotice.heartLinkOnlineLevel,
      durationSeconds: 10,
      dismissOnBarrier: true,
    );
  }

  static Future<void> joinRoom(HeartLinkInfo info) async {
    final rid = info.rid.toInt();
    if (rid <= 0) return;
    if (isExpired(info)) {
      AppToast.info('This invitation has expired');
      return;
    }
    AppGlobalNotice.dismiss();
    await AppJumper.toRoom(rid, joinSource: JoinSource.HEART_LINK_INVITE);
  }
}

/// 白底粉字按钮。对齐 oumi `JRGradientText` + 白 Stadium。
class HeartLinkInviteActionBtn extends StatelessWidget {
  const HeartLinkInviteActionBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.width,
    this.height,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final h = height ?? 44.w;
    return CmButton(
      Container(
        width: width,
        height: h,
        alignment: Alignment.center,
        decoration: const ShapeDecoration(color: AppColors.white, shape: StadiumBorder()),
        child: ShaderMask(
          shaderCallback: (rect) => HeartLinkInviteNotice.inviteBtnGradient.createShader(rect),
          child: CMText.text(label).setSpSize(fontSize).setWeight(.w600),
        ),
      ),
      padding: EdgeInsets.all(3.w),
      background: AppColors.white.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(100),
      onTap: onTap,
    );
  }
}

/// 匹配双方头像 + 心形。对齐 oumi `HeartLinkUserInfo`。
class HeartLinkInviteMatchPair extends StatelessWidget {
  const HeartLinkInviteMatchPair({super.key, required this.info, this.small = false});

  final HeartLinkInfo info;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final imgW = small ? 100.w : 140.w;
    final imgH = small ? 43.w : 60.w;
    final imgP = small ? 34.w : 44.w;
    final imgB = small ? 18.w : 22.w;
    final avatar = small ? 42.w : 60.w;
    final pad = 30.w;
    final numTop = small ? 10.w : 17.w;
    final nameStyle = TextStyle(
      color: AppColors.white,
      fontSize: small ? 11.sp : 12.sp,
      fontWeight: small ? FontWeight.w500 : FontWeight.w600,
    );
    final leftName = info.uid1.toInt() == SessionInfo.uid
        ? 'Me'
        : (info.name1.trim().isEmpty ? 'Guest' : info.name1);
    final rightName = info.name2.trim().isEmpty ? 'Secret Match' : info.name2;
    final rightAvatar = info.avatar2.trim().isEmpty ? AppAssets.htSecretAvatar : info.avatar2;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: EdgeInsets.only(left: imgP + pad, right: imgP + pad, bottom: imgB),
          child: Chimo.image(AppAssets.htInfoHeart, width: imgW, height: imgH, fit: BoxFit.contain),
        ),
        Positioned(
          left: 0,
          top: 2.w,
          child: SizedBox(
            width: avatar + 2 * pad,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1),
                  ),
                  child: Chimo.image(
                    info.avatar1,
                    width: avatar,
                    height: avatar,
                    circle: true,
                    fallbackAsset: AppAssets.avatarPlace,
                  ),
                ),
                2.vGap,
                CMText.text(
                  leftName,
                  style: nameStyle,
                ).setMaxLines(1).setOverflow(TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 2.w,
          child: SizedBox(
            width: avatar + 2 * pad,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 1),
                  ),
                  child: Chimo.image(
                    rightAvatar,
                    width: avatar,
                    height: avatar,
                    circle: true,
                    fallbackAsset: AppAssets.htSecretAvatar,
                  ),
                ),
                2.vGap,
                CMText.text(
                  rightName,
                  style: nameStyle,
                ).setMaxLines(1).setOverflow(TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
        Positioned(
          top: numTop,
          child: CMText.text(
            '${info.matchValue}%',
          ).setColor(AppColors.white).setSpSize(small ? 13 : 16).setWeight(FontWeight.w700),
        ),
        if (!small) Positioned(top: 51.w, child: CMText.text('Matching Value').setSpSize(9)),
      ],
    );
  }
}

class _InfoBag extends StatelessWidget {
  const _InfoBag({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: Container(
        width: 343.w,
        height: 218.w,
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(image: AppImage.providerOf(AppAssets.htInfoBg)!, fit: BoxFit.fill),
        ),
        child: child,
      ),
    );
  }
}

class _UserInviteCard extends StatefulWidget {
  const _UserInviteCard({required this.info});

  final HeartLinkInfo info;

  @override
  State<_UserInviteCard> createState() => _UserInviteCardState();
}

class _UserInviteCardState extends State<_UserInviteCard> {
  int _seconds = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _seconds -= 1;
        if (_seconds <= 0) {
          _timer?.cancel();
          HeartLinkInviteNotice.joinRoom(widget.info);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InfoBag(
      padding: EdgeInsets.only(top: 16.w, left: 16.w, right: 16.w, bottom: 8.w),
      child: Column(
        children: [
          CMText.text('Match Found!').setSpSize(16).setWeight(.w700),
          11.vGap,
          HeartLinkInviteMatchPair(info: widget.info),
          const Spacer(),
          HeartLinkInviteActionBtn(
            label: 'Chat Now',
            width: 280.w,
            onTap: () {
              _timer?.cancel();
              HeartLinkInviteNotice.joinRoom(widget.info);
            },
          ),
          6.vGap,
          CMText.text(
            'Joining in $_seconds seconds...',
          ).setSpSize(11).setWeight(.w500).setColor(AppColors.white.withValues(alpha: 0.8)),
        ],
      ),
    );
  }
}

class _GsInviteCard extends StatelessWidget {
  const _GsInviteCard({required this.info});

  final HeartLinkInfo info;

  Future<void> _result(int result) async {
    final rid = info.rid.toInt();
    if (rid > 0) {
      await ChimoApis.heartLink.inviteResult(rid: rid, result: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = info.name1.trim().isEmpty ? 'Host' : info.name1;
    final room = info.ridName.trim().isEmpty ? 'Heart Link Room' : info.ridName;
    return Stack(
      children: [
        _InfoBag(
          padding: EdgeInsets.only(top: 16.w, left: 24.w, right: 24.w, bottom: 16.w),
          child: Column(
            children: [
              Row(
                children: [
                  Chimo.image(
                    info.avatar1,
                    width: 60.w,
                    height: 60.w,
                    circle: true,
                    fallbackAsset: AppAssets.avatarPlace,
                  ),
                  12.hGap,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CMText.text(
                          name,
                        ).setSpSize(16).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                        12.vGap,
                        Row(
                          children: [
                            Chimo.image(AppAssets.htHouseIcon, width: 12.w, height: 12.w),
                            6.hGap,
                            Flexible(
                              child: CMText.text(
                                room,
                              ).setSpSize(11).setMaxLines(1).setOverflow(.ellipsis),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              8.vGap,
              Container(
                height: 62.w,
                alignment: Alignment.center,
                padding: EdgeInsets.only(top: 4.w, left: 8.w, right: 6.w),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AppImage.providerOf(AppAssets.htTextArrowBg)!,
                    fit: BoxFit.fill,
                  ),
                ),
                child: CMText.text(
                  'The host invites you to join the Heartlink Room. Join now to interact with the audience!',
                ).setSpSize(12).setWeight(.w500).setColor(AppColors.black1C1C1E).setHeight(1.25),
              ),
              const Spacer(),
              Row(
                children: [
                  CmWidget(child: CMText.text('Later').setSpSize(16).setWeight(.w800))
                      .setSize(width: 139.w, height: 44.w)
                      .setAlignment(Alignment.center)
                      .setRadius(30.w)
                      .setBorder(Border.all(color: AppColors.white, width: 1.w))
                      .setOnTap(() async {
                        await _result(0);
                        AppGlobalNotice.dismiss();
                      }),
                  const Spacer(),
                  HeartLinkInviteActionBtn(
                    label: 'Start Now',
                    width: 139.w,
                    onTap: () async {
                      await _result(1);
                      await HeartLinkInviteNotice.joinRoom(info);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: 16.w,
          right: 16.w,
          child: CmWidget(
            child: Icon(Icons.close, size: 14.w, color: AppColors.white.withValues(alpha: 0.5)),
          ).setOnTap(AppGlobalNotice.dismiss),
        ),
      ],
    );
  }
}

class _OnlineCard extends StatelessWidget {
  const _OnlineCard({required this.info});

  final HeartLinkInfo info;

  @override
  Widget build(BuildContext context) {
    final name = info.name1.trim().isEmpty ? 'Your Heartie' : info.name1;
    return Stack(
      children: [
        _InfoBag(
          padding: EdgeInsets.only(top: 16.w, left: 24.w, right: 24.w, bottom: 16.w),
          child: Column(
            children: [
              Chimo.image(
                info.avatar1,
                width: 60.w,
                height: 60.w,
                circle: true,
                fallbackAsset: AppAssets.avatarPlace,
              ),
              4.vGap,
              CMText.text(name).setSpSize(16).setWeight(.w600),
              4.vGap,
              CMText.text(
                'Good news! $name is online, ready to chat with you!',
              ).setSpSize(12).setWeight(.w500).setTextAlign(.center),
              const Spacer(),
              HeartLinkInviteActionBtn(
                label: 'Start Chat',
                width: 280.w,
                onTap: () {
                  AppGlobalNotice.dismiss();
                  final emId = info.emId.trim();
                  if (emId.isEmpty) {
                    AppToast.info('Chat unavailable');
                    return;
                  }
                  AppJumper.toChat(emId);
                },
              ),
            ],
          ),
        ),
        Positioned(
          top: 16.w,
          right: 16.w,
          child: CmWidget(
            child: Icon(Icons.close, size: 14.w, color: AppColors.white.withValues(alpha: 0.5)),
          ).setOnTap(AppGlobalNotice.dismiss),
        ),
      ],
    );
  }
}

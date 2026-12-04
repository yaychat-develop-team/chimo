import 'package:flutter/cupertino.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

import '../../../../../app/app_jumper.dart';
import '../../../../../app/chimo_api.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/room_cp.pb.dart';
import '../../../../../common/theme/app_bottom_sheet.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/app_toast.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../../../common/utils/text_fmt.dart';
import '../../../../../common/widgets/app_image.dart';
import '../../../../../common/widgets/app_pull_refresh.dart';

/// 心动榜 Heart Rank。布局对齐 Cosmic Lounge 设计图。
///
/// 顶部翅膀头图参考 [CpRelationSheet]；列表行为双头像叠心 + 双昵称。
class CpRankSheet extends StatefulWidget {
  const CpRankSheet({super.key});

  static Future<void> show() {
    return AppBottomSheet.show<void>(isScrollControlled: true, child: const CpRankSheet());
  }

  @override
  State<CpRankSheet> createState() => _CpRankSheetState();
}

class _CpRankSheetState extends State<CpRankSheet> {
  static double get _wingH => 150.w;
  static double get _avatarSize => 54.w;

  static const _nameTop = Color(0xFF8B69F6);
  static const _nameBottom = Color(0xFFEC6E96);
  static const _rankPink = Color(0xFFFF547E);
  static const _scoreBrown = Color(0xFFB25632);
  static const _rowBg = Color(0x33FFB6D0);

  List<CPHeartRankItem> _rankList = [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    final result = await ChimoApis.cp.heartRank();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _rankList = result.ok ? result.data?.rankList.toList() ?? [] : [];
    });
    if (!result.ok) {
      AppToast.error(result.message.isEmpty ? 'Load failed' : result.message);
    }
  }

  String _nick(String name) {
    if (name.isEmpty) return ' ';
    return name.length <= 6 ? name : '${name.substring(0, 6)}…';
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.75;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: Chimo.image(AppAssets.cpHeartRankBg, fit: BoxFit.cover)),
          Column(
            children: [
              16.vGap,
              CMText.text(
                'Heart Rank',
              ).setSpSize(16).setWeight(.w800).setColor(AppColors.black111111).setHeight(1.2),
              Expanded(
                child: Column(
                  children: [
                    if (_rankList.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.w, 16.w, 0),
                        child: _rankNo1Card(_rankList.first),
                      ),
                    Expanded(
                      child: AppPullRefresh.list(
                        onRefresh: () => _loadData(silent: true),
                        accentColor: _rankPink,
                        padding: EdgeInsets.fromLTRB(16.w, 6.w, 16.w, 16.w + bottom),
                        itemCount: _rankList.skip(1).length,
                        emptyBuilder: () => _loading
                            ? const Center(child: CupertinoActivityIndicator(color: _rankPink))
                            : Center(
                                child: CmButton(
                                  CMText.text('No data\nRetry')
                                      .setSize(14)
                                      .setWeight(.w500)
                                      .setColor(_rankPink)
                                      .setTextAlign(.center),
                                  padding: const EdgeInsets.all(12),
                                  onTap: _loadData,
                                ),
                              ),
                        itemBuilder: (context, index) => _rankItem(index + 2, _rankList[index + 1]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// NO.1：翅膀 + 皇冠 + 双头像粉条昵称 + 金条心动值。
  Widget _rankNo1Card(CPHeartRankItem item) {
    return SizedBox(
      height: _wingH,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Chimo.image(
              AppAssets.cpWingCard,
              width: double.infinity,
              height: _wingH,
              fit: BoxFit.fitHeight,
            ),
          ),
          // 双头像（叠在翅膀中央心形上）
          Positioned(
            bottom: 30.w,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [_topUser(item.from), 4.hGap, _topUser(item.to)],
              ),
            ),
          ),
          // 冠军皇冠：贴在双头像上方缺口
          Positioned(
            top: 18.w,
            child: Chimo.image(AppAssets.cpRankNo1, height: 32.w, fit: BoxFit.fitHeight),
          ),
          // 金条心动值
          Positioned(
            top: _wingH - 28.w,
            left: 0,
            right: 0,
            child: Center(
              child: CMText.text(TextFmt.wan(item.heart.toInt()))
                  .setColor(_scoreBrown)
                  .setSpSize(14)
                  .setWeight(FontWeight.w800)
                  .setFontStyle(FontStyle.italic)
                  .setHeight(1)
                  .setShadows([Shadow(color: Colors.white.withValues(alpha: 0.55), blurRadius: 2)])
                  .setTextAlign(TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topUser(RankUser user) {
    return CmWidget(
      child: SizedBox(
        width: _avatarSize,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _avatarSize,
              height: _avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFFD56A), width: 2),
              ),
              child: AppImage.avatar(user.avatar, size: _avatarSize - 4.w),
            ),
            Transform.translate(
              offset: Offset(0, -8.w),
              child: Container(
                constraints: BoxConstraints(maxWidth: _avatarSize + 12.w),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.r),
                  gradient: const LinearGradient(colors: [Color(0xFFFF7AB8), Color(0xFFFF4D9A)]),
                ),
                child: CMText.text(_nick(user.nickname))
                    .setSpSize(10)
                    .setWeight(.w600)
                    .setHeight(1.1)
                    .setMaxLines(1)
                    .setTextAlign(.center)
                    .setOverflow(.ellipsis),
              ),
            ),
          ],
        ),
      ),
    ).setOnTap(
      () => AppJumper.showUserProfileSheet(
        uid: '${user.id}',
        name: user.nickname,
        avatar: user.avatar,
      ),
    );
  }

  /// 2+：排名 | 叠头像+心 | 双昵称 | 心动值
  Widget _rankItem(int rank, CPHeartRankItem item) {
    return CmWidget(
          child: Row(
            children: [
              SizedBox(
                width: 28.w,
                child: CMText.text('$rank')
                    .setSpSize(16)
                    .setWeight(.w900)
                    .setColor(_rankPink)
                    .setHeight(1)
                    .setTextAlign(.center),
              ),
              4.hGap,
              _pairAvatars(item.from, item.to),
              10.hGap,
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _nameLine(item.from.nickname, _nameTop),
                    4.vGap,
                    _nameLine(item.to.nickname, _nameBottom),
                  ],
                ),
              ),
              Chimo.image(AppAssets.cpRankLoveIcon, width: 14, height: 12),
              4.hGap,
              CMText.text(
                TextFmt.wan(item.heart.toInt()),
              ).setSpSize(13).setWeight(.w700).setColor(_rankPink).setHeight(1),
            ],
          ),
        )
        .setSize(height: 64.w)
        .setMargin(EdgeInsets.only(bottom: 8.w))
        .setPadding(EdgeInsets.symmetric(horizontal: 12.w))
        .setBackground(_rowBg)
        .setRadius(36.r);
  }

  Widget _nameLine(String name, Color color) {
    return UnconstrainedBox(
      child: Container(
        height: 17.w,
        alignment: Alignment.center,
        child: CMText.text(_nick(name))
            .setSpSize(12)
            .setWeight(.w600)
            .setColor(color)
            .setHeight(1.15)
            .setMaxLines(1)
            .setOverflow(.ellipsis),
      ),
    );
  }

  Widget _pairAvatars(RankUser from, RankUser to) {
    final size = 42.w;
    return SizedBox(
      width: size * 2,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [_tapAvatar(from, size), _tapAvatar(to, size)],
          ),
          Positioned(
            bottom: 8.w,
            child: Chimo.image(AppAssets.cpRankLoveImg, height: 18.w, fit: BoxFit.fitHeight),
          ),
        ],
      ),
    );
  }

  Widget _tapAvatar(RankUser user, double size) {
    return GestureDetector(
      onTap: () => AppJumper.showUserProfileSheet(
        uid: '${user.id}',
        name: user.nickname,
        avatar: user.avatar,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.white, width: 1.5),
        ),
        child: AppImage.avatar(user.avatar, size: size - 3.w),
      ),
    );
  }
}

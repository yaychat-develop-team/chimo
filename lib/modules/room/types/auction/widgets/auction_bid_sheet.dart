import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../app/app_jumper.dart';
import '../../../../../app/chimo_api.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/models/server_client/auction.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_button.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/theme/cm_widget.dart';
import '../../../../../common/utils/app_toast.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../../../common/utils/text_fmt.dart';
import '../../../../../common/widgets/app_blur_backdrop.dart';
import '../../../model/mic_seat.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 出价面板。UI 对齐 Cosmic Lounge Raise Bid；逻辑对齐 joyride `AuctionBidPage`。
class AuctionBidSheet extends StatefulWidget {
  const AuctionBidSheet({super.key, required this.sessionId, this.artist});

  final int sessionId;
  final MicSeat? artist;

  static const balanceShortCode = 1001510100;

  static Future<void> show({required int sessionId, MicSeat? artist}) {
    return Get.bottomSheet<void>(
      AuctionBidSheet(sessionId: sessionId, artist: artist),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<AuctionBidSheet> createState() => _AuctionBidSheetState();
}

class _AuctionBidSheetState extends State<AuctionBidSheet> {
  AuctionBidInfo? _info;
  var _select = 0;
  var _loading = true;
  var _bidding = false;

  int get _addBid {
    final list = _info?.increaseBid ?? const [];
    if (list.isEmpty || _select < 0 || _select >= list.length) return 0;
    return list[_select].toInt();
  }

  int get _raiseTo {
    final last = _info?.lastBid.toInt() ?? 0;
    return last + _addBid;
  }

  bool get _hasLastBid => (_info?.lastBid.toInt() ?? 0) > 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final result = await ChimoApis.auction.bidInfo(widget.sessionId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.ok && result.data != null) {
        _info = result.data;
        _select = 0;
      } else if (!result.ok) {
        AppToast.error(result.message.isEmpty ? 'Load bid info failed' : result.message);
      }
    });
  }

  Future<void> _bid() async {
    final info = _info;
    if (info == null || _addBid <= 0 || _bidding) return;
    if (info.balance.toInt() < _addBid) {
      await AppJumper.showRechargeSheet(price: _addBid, onSuccess: () => _refresh());
      return;
    }
    setState(() => _bidding = true);
    final result = await ChimoApis.auction.bid(sessionId: widget.sessionId, amount: _addBid);
    if (!mounted) return;
    setState(() => _bidding = false);
    if (result.ok) {
      Get.back<void>();
      return;
    }
    if (result.code == AuctionBidSheet.balanceShortCode) {
      await AppJumper.showRechargeSheet(price: _addBid, onSuccess: () => _refresh());
      return;
    }
    AppToast.error(result.message.isEmpty ? 'Bid failed' : result.message);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AppBlurBackdrop(
      blur: 28,
      color: AppColors.black111DE5.withValues(alpha: 0.92),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 16.w + bottom),
        child: _loading || _info == null
            ? SizedBox(
                height: 160.w,
                child: const Center(child: CupertinoActivityIndicator(color: AppColors.white)),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(),
                  16.vGap,
                  _artistCard(_info!),
                  16.vGap,
                  _balanceRow(_info!),
                  12.vGap,
                  _increments(_info!),
                  24.vGap,
                  _confirmBtn(),
                ],
              ),
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 28.w,
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          CMText.text(
            'Raise Bid',
          ).setSpSize(17).setWeight(.w700).setHeight(1.2).setTextAlign(.center),
          Positioned(
            right: 0,
            top: 0,
            child: CmWidget(
              child: Icon(Icons.close, size: 22.w, color: AppColors.white70),
            ).setPadding(EdgeInsets.all(4.w)).setOnTap(AppJumper.back),
          ),
        ],
      ),
    );
  }

  Widget _artistCard(AuctionBidInfo info) {
    final artist = widget.artist;
    final name = (artist?.name.trim().isNotEmpty == true) ? artist!.name : info.artist.nickname;
    final avatar = (artist?.avatar.trim().isNotEmpty == true) ? artist!.avatar : info.artist.avatar;
    return CmWidget(
          child: Row(
            children: [
              ClipOval(
                child: avatar.trim().isEmpty
                    ? CmWidget()
                          .setSize(width: 48.w, height: 48.w)
                          .setBackground(AppColors.white.withValues(alpha: 0.12))
                    : Chimo.image(avatar, width: 48.w, height: 48.w, fit: BoxFit.cover),
              ),
              10.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text(name)
                        .setSpSize(14)
                        .setWeight(.w600)
                        .setHeight(1.2)
                        .setMaxLines(1)
                        .setOverflow(.ellipsis),
                    6.vGap,
                    Row(
                      children: [
                        CMText.text('Current Value: ')
                            .setSpSize(12)
                            .setColor(AppColors.white.withValues(alpha: 0.5))
                            .setHeight(1.2),
                        Chimo.image(AppAssets.auctionCoin, width: 14.w, height: 14.w),
                        2.hGap,
                        CMText.text(
                          TextFmt.toCommaValue(info.currentValue.toInt()),
                        ).setSpSize(12).setColor(AppColors.yellowFDE42B).setHeight(1.2),
                      ],
                    ),
                  ],
                ),
              ),
              12.hGap,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chimo.image(AppAssets.auctionCoin, width: 14.w, height: 14.w),
                      2.hGap,
                      CMText.text(TextFmt.toCommaValue(info.lastBid.toInt()))
                          .setSpSize(12)
                          .setWeight(.w600)
                          .setColor(AppColors.yellowFDE42B)
                          .setHeight(1.2),
                    ],
                  ),
                  6.vGap,
                  CMText.text(
                    'Your Bid',
                  ).setSpSize(12).setColor(AppColors.white.withValues(alpha: 0.45)).setHeight(1.2),
                ],
              ),
            ],
          ),
        )
        .setPadding(EdgeInsets.fromLTRB(12.w, 14.w, 12.w, 14.w))
        .setBackground(AppColors.white.withValues(alpha: 0.06))
        .setRadius(16.r);
  }

  Widget _balanceRow(AuctionBidInfo info) {
    final raise = TextFmt.toCommaValue(_raiseTo);
    return Row(
      children: [
        CMText.text(
          'Balance: ',
        ).setSpSize(12).setColor(AppColors.white.withValues(alpha: 0.5)).setHeight(1.2),
        Chimo.image(AppAssets.auctionCoin, width: 14.w, height: 14.w),
        2.hGap,
        CMText.text(
          TextFmt.toCommaValue(info.balance.toInt()),
        ).setSpSize(12).setColor(AppColors.yellowFDE42B).setHeight(1.2),
        const Spacer(),
        Flexible(
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.5),
                fontSize: 12.sp,
                height: 1.2,
              ),
              children: [
                const TextSpan(text: 'Raise bid to '),
                TextSpan(
                  text: '$raise Coins',
                  style: const TextStyle(color: AppColors.white),
                ),
              ],
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _increments(AuctionBidInfo info) {
    final list = info.increaseBid;
    if (list.isEmpty) {
      return CMText.text('No bid steps').setColor(AppColors.white.withValues(alpha: 0.5));
    }
    return GridView.builder(
      shrinkWrap: true,
      itemCount: list.length,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 108 / 78,
        mainAxisSpacing: 9.w,
        crossAxisSpacing: 9.w,
      ),
      itemBuilder: (context, index) {
        final selected = index == _select;
        final amount = list[index].toInt();
        return CmWidget(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CMText.text(
                    '${_hasLastBid ? '+' : ''}${TextFmt.toCommaValue(amount)}',
                  ).setSpSize(18).setWeight(.w700).setHeight(1.1),
                  2.vGap,
                  CMText.text('Coins')
                      .setSpSize(12)
                      .setWeight(.w500)
                      .setColor(AppColors.white.withValues(alpha: 0.5))
                      .setHeight(1.2),
                ],
              ),
            )
            .setAlignment(Alignment.center)
            .setBackground(AppColors.white.withValues(alpha: 0.08))
            .setRadius(12.r)
            .setBorder(
              Border.all(
                color: selected ? AppColors.green00F875 : AppColors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            )
            .setOnTap(() => setState(() => _select = index));
      },
    );
  }

  Widget _confirmBtn() {
    return CmButton(
          _bidding
              ? SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.black1C1C1E,
                  ),
                )
              : CMText.text(
                  'Raise Bid',
                ).setSpSize(16).setWeight(.w800).setColor(AppColors.black1C1C1E).setHeight(1),
        )
        .setHeight(48)
        .setGradient(AppColors.primaryGradient)
        .setRadius(24.r)
        .setOpacity(_bidding ? 0.55 : 1)
        .setOnTap(_bidding ? null : _bid);
  }
}

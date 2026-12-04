import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Wallet / Wealth Level / Peerage 三卡。底图自带右侧 3D 图标。
class MeActionCards extends StatelessWidget {
  const MeActionCards({
    super.key,
    required this.coinText,
    required this.wealthText,
    required this.peerageText,
    this.onWalletTap,
    this.onLevelTap,
    this.onPeerageTap,
  });

  final String coinText;
  final String wealthText;
  final String peerageText;
  final VoidCallback? onWalletTap;
  final VoidCallback? onLevelTap;
  final VoidCallback? onPeerageTap;

  static const _gold = Color(0xFFFFD54A);
  static const _peerageSub = Color(0xFFD7C4FF);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62.w,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Card(
              asset: AppAssets.mineCardWallet,
              onTap: onWalletTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CMText.text('Wallet')
                      .setSpSize(13)
                      .setWeight(.w700)
                      .setHeight(1.1)
                      .setMaxLines(1)
                      .setOverflow(.ellipsis),
                  6.vGap,
                  Row(
                    children: [
                      Chimo.image(AppAssets.coin, width: 14, height: 14),
                      3.hGap,
                      Flexible(
                        child: CMText.text(coinText)
                            .setSpSize(13)
                            .setWeight(.w800)
                            .setColor(_gold)
                            .setHeight(1.1)
                            .setMaxLines(1)
                            .setOverflow(.ellipsis),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          8.hGap,
          Expanded(
            child: _Card(
              asset: AppAssets.mineCardWealth,
              onTap: onLevelTap,
              child: _TitleSub(title: 'Wealth Level', sub: wealthText, subColor: _gold),
            ),
          ),
          8.hGap,
          Expanded(
            child: _Card(
              asset: AppAssets.mineCardPeerage,
              onTap: onPeerageTap,
              child: _TitleSub(title: 'Peerage', sub: peerageText, subColor: _peerageSub),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleSub extends StatelessWidget {
  const _TitleSub({required this.title, required this.sub, required this.subColor});

  final String title;
  final String sub;
  final Color subColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CMText.text(
          title,
        ).setSpSize(12).setWeight(.w700).setHeight(1.1).setMaxLines(1).setOverflow(.ellipsis),
        6.vGap,
        CMText.text(sub)
            .setSpSize(12)
            .setWeight(.w700)
            .setColor(subColor)
            .setHeight(1.1)
            .setMaxLines(1)
            .setOverflow(.ellipsis),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.asset, required this.child, this.onTap});

  final String asset;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Chimo.image(asset, fit: BoxFit.cover),
          Padding(padding: const EdgeInsets.fromLTRB(10, 8, 8, 8), child: child),
        ],
      ),
    ).setRadius(14).setOnTap(onTap);
  }
}

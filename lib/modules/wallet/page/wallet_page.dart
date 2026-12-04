import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/cash.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/widgets/app_pull_refresh.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../app/app_jumper.dart';
import '../logic/wallet_logic.dart';
import 'package:chimo/common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 我的钱包：余额 + 来自 cash 接口的充值套餐。
class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  late final WalletLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(WalletLogic());
  }

  @override
  void dispose() {
    if (Get.isRegistered<WalletLogic>()) Get.delete<WalletLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final options = logic.options.toList();
      final selectedIndex = logic.selectedIndex.value;
      final selected = logic.selected;
      return AppScaffold(
        appBar: AppNavBar(title: 'My Wallet'),
        backdrop: Chimo.image(
          AppAssets.walletBg,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppPullRefresh(
                onRefresh: logic.load,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                topSlivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _BalanceCard(
                          balanceText: logic.balanceText,
                          onDetails: AppJumper.toCoinsDetails,
                        ),
                        28.vGap,
                        CMText.text('Recharge').setSpSize(18).setWeight(.w700),
                        14.vGap,
                      ],
                    ),
                  ),
                ],
                slivers: [
                  if (options.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CupertinoActivityIndicator(color: AppColors.green00D68F),
                      ),
                    ),
                  SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.15,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _RechargeTile(
                        option: options[index],
                        selected: index == selectedIndex,
                        onTap: () => logic.select(index),
                      ),
                      childCount: options.length,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: CmButton(
                CMText.text(
                  selected == null ? 'Top Up' : 'Top Up ${chargePriceLabel(selected)} Now',
                ).setSpSize(17).setWeight(.w700).setColor(Colors.black),
                height: 54,
                width: double.infinity,
                background: AppColors.green1BBA77,
                borderRadius: BorderRadius.circular(27),
                onTap: () => logic.topUp(),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balanceText, required this.onDetails});

  final String balanceText;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 102,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.green1BBA77,
        borderRadius: BorderRadius.circular(28),
        image: AppImage.decorationImage(
          AppAssets.walletTopBg,
          fit: BoxFit.cover,
          opacity: 0.34,
          alignment: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          Chimo.image(AppAssets.coin, width: 42, height: 42),
          12.hGap,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CMText.text('My Coins').setSpSize(18).setWeight(.w700).setColor(Colors.black87),
                2.vGap,
                CMText.text(
                  balanceText,
                ).setSpSize(24).setWeight(.w800).setColor(Colors.black).setHeight(1.1),
              ],
            ),
          ),
          CmButton(
            CMText.text('Details').setSpSize(16).setWeight(.w600).setColor(Colors.black),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            background: Colors.white,
            borderRadius: BorderRadius.circular(18),
            onTap: onDetails,
          ),
        ],
      ),
    );
  }
}

class _RechargeTile extends StatelessWidget {
  const _RechargeTile({required this.option, required this.selected, required this.onTap});

  final CashChargeProductListItem option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Chimo.image(AppAssets.coin, width: 28, height: 28),
                10.hGap,
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text('${option.coin.toInt()}').setSpSize(18).setWeight(.w700),
                    2.vGap,
                    CMText.text(
                      chargePriceLabel(option),
                    ).setSpSize(13).setWeight(.w500).setColor(AppColors.gray9A9A9A),
                  ],
                ),
              ],
            ),
          ),
        )
        .setBackground(AppColors.black1C1C1E)
        .setRadius(16)
        .setBorder(
          Border.all(color: selected ? AppColors.green1BBA77 : Colors.transparent, width: 1.5),
        )
        .setOnTap(onTap);
  }
}

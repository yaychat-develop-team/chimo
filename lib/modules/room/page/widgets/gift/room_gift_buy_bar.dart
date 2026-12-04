import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../app/app_jumper.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../logic/room_gift_logic.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

/// 礼物面板底栏：余额 + 充值 + 按 [action] 切换 Gift / Unlock / Open / Apply。
class RoomGiftBuyBar extends StatelessWidget {
  const RoomGiftBuyBar({
    super.key,
    required this.bottomInset,
    required this.balance,
    required this.qty,
    required this.busy,
    required this.sending,
    required this.action,
    required this.unlockLabel,
    this.applyHint = '',
    required this.onPickQty,
    required this.onSend,
    required this.onUnlock,
    required this.onOpen,
    required this.onApply,
  });

  final double bottomInset;
  final int balance;
  final int qty;
  final bool busy;
  final bool sending;
  final RoomGiftBuyAction action;
  final String unlockLabel;
  final String applyHint;
  final VoidCallback onPickQty;
  final VoidCallback onSend;
  final VoidCallback onUnlock;
  final VoidCallback onOpen;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottomInset),
      // 半透明渐变，让下方 Lucky tips 上沿仍可见（对齐 joyride buyPanel）。
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.rgba(21, 21, 35, 0.55), AppColors.rgba(21, 21, 35, 1)],
        ),
      ),
      child: Row(
        children: [
          Chimo.image(AppAssets.coin, width: 18, height: 18),
          6.hGap,
          CMText.text('$balance').setSpSize(14).setWeight(.w700),
          10.hGap,
          CmWidget(
                child: CMText.text(
                  'Top-Up >',
                ).setSpSize(12).setWeight(.w500).setColor(AppColors.green29EEAA),
              )
              .setSize(height: 28)
              .setPadding(const EdgeInsets.symmetric(horizontal: 12))
              .setAlignment(Alignment.center)
              .setBackground(AppColors.green1A3A28)
              .setRadius(14)
              .setOnTap(() => AppJumper.showRechargeSheet()),
          const Spacer(),
          _trailing(),
        ],
      ),
    );
  }

  Widget _trailing() {
    switch (action) {
      case RoomGiftBuyAction.blocked:
        return CMText.text('This item cannot be sent').setSpSize(12).setColor(AppColors.gray9A9A9A);
      case RoomGiftBuyAction.unlock:
        return GestureDetector(
          onTap: onUnlock,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: const ShapeDecoration(
              shape: StadiumBorder(),
              gradient: LinearGradient(colors: [Color(0xFFF7D7B9), Color(0xFFE7B07E)]),
            ),
            child: CMText.text(
              unlockLabel,
            ).setSpSize(13).setWeight(.w600).setColor(const Color(0xFF3E2C1E)),
          ),
        );
      case RoomGiftBuyAction.open:
        return _ActionButton(label: 'Open', onTap: onOpen, busy: sending);
      case RoomGiftBuyAction.apply:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (applyHint.isNotEmpty) ...[
              SizedBox(
                width: 120.w,
                child: CMText.text(
                  applyHint,
                ).setSpSize(11).setColor(AppColors.white70).setMaxLines(2).setOverflow(.ellipsis),
              ),
              12.hGap,
            ],
            _ActionButton(label: 'Apply', onTap: onApply, busy: sending),
          ],
        );
      case RoomGiftBuyAction.send:
        return _QtyGiftPill(
          qty: qty,
          busy: busy,
          sending: sending,
          onPickQty: onPickQty,
          onSend: onSend,
        );
    }
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onTap, required this.busy});

  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return CmButton(
      busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.black),
            )
          : CMText.text(label).setSpSize(14).setWeight(.w500).setColor(AppColors.black1F2518),
      width: 72,
      height: 32,
      gradient: LinearGradient(colors: [AppColors.green00FEA8, AppColors.green00F875]),
      borderRadius: BorderRadius.circular(20),
      onTap: busy ? null : onTap,
    );
  }
}

/// 设计稿：数量 + Gift 合成一个胶囊（左白字数量，右实心 Gift）。
class _QtyGiftPill extends StatelessWidget {
  const _QtyGiftPill({
    required this.qty,
    required this.busy,
    required this.sending,
    required this.onPickQty,
    required this.onSend,
  });

  final int qty;
  final bool busy;
  final bool sending;
  final VoidCallback onPickQty;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            children: [
              Expanded(
                child: CmWidget(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CMText.text('$qty').setSpSize(14).setWeight(.w600),
                      const Icon(Icons.arrow_drop_down_rounded, color: AppColors.white, size: 20),
                    ],
                  ),
                ).setPadding(const EdgeInsets.only(left: 14, right: 4)).setOnTap(onPickQty),
              ),
              GestureDetector(
                onTap: busy ? null : onSend,
                child: Container(
                  height: double.infinity,
                  width: 60.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [AppColors.green00FEA8, AppColors.green00F875],
                    ),
                  ),
                  child: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.black),
                        )
                      : CMText.text(
                          'Gift',
                        ).setSpSize(14).setWeight(.w500).setColor(AppColors.black1F2518),
                ),
              ),
            ],
          ),
        )
        .setSize(width: 132.w, height: 32.w)
        .setRadius(20)
        .setBorder(Border.all(color: AppColors.green29EEAA, width: 1.5));
  }
}

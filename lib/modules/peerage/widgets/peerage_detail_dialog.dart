import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/knight.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 爵位权益详情。对齐 joyride `MineKnightDetailDialog`（用 PageView 替代 Swiper）。
class PeerageDetailDialog extends StatefulWidget {
  const PeerageDetailDialog({super.key, required this.levelItem, required this.initialIndex});

  final KnightConfigLevelItem levelItem;
  final int initialIndex;

  static Future<void> show(KnightConfigLevelItem levelItem, int initialIndex) {
    return Get.dialog(
      PeerageDetailDialog(levelItem: levelItem, initialIndex: initialIndex),
      barrierDismissible: true,
    );
  }

  @override
  State<PeerageDetailDialog> createState() => _PeerageDetailDialogState();
}

class _PeerageDetailDialogState extends State<PeerageDetailDialog> {
  late final PageController _pages;

  @override
  void initState() {
    super.initState();
    _pages = PageController(
      initialPage: widget.initialIndex.clamp(0, widget.levelItem.list.length - 1),
      viewportFraction: 0.72,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.levelItem.list;
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 320,
              child: PageView.builder(
                controller: _pages,
                itemCount: list.length,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: _Card(item: list[index]),
                ),
              ),
            ),
            20.vGap,
            CmWidget(
              child: Chimo.image(AppAssets.peerageClose, width: 24, height: 24),
            ).setOnTap(Get.back),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.item});

  final KnightPrivilegeItem item;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: item.open
                          ? AppImage.image(item.image, width: 208, height: 150, fit: BoxFit.cover)
                          : Stack(
                              children: [
                                Chimo.image(AppAssets.peerageDefaultImg, width: 208, height: 150),
                                CmWidget(
                                      child: CMText.text('Locked').setSpSize(14).setWeight(.w600),
                                    )
                                    .setSize(width: 208, height: 150)
                                    .setBackground(AppColors.black.withValues(alpha: 0.5))
                                    .setAlignment(Alignment.center),
                              ],
                            ),
                    ),
                    14.vGap,
                    CMText.text(
                      item.shortMessage,
                    ).setSpSize(15).setWeight(.w500).setColor(Color(0xFFF6CBA8)),
                    4.vGap,
                    CMText.text(item.contentMessage)
                        .setSpSize(12)
                        .setColor(Color(0xFF898989))
                        .setMaxLines(3)
                        .setTextAlign(.center)
                        .setOverflow(.ellipsis),
                  ],
                ),
              ),
              const Spacer(),
              CmWidget(
                    child: CMText.text(item.activeMinLevelMessage)
                        .setSpSize(11)
                        .setColor(const Color(0xFFF6CBA8).withValues(alpha: 0.5))
                        .setTextAlign(.center),
                  )
                  .setSize(width: double.infinity)
                  .setBackground(AppColors.white.withValues(alpha: 0.05))
                  .setPadding(const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
            ],
          ),
        )
        .setSize(width: 240, height: 320)
        .setRadius(12)
        .setBorder(Border.all(color: const Color(0xFFFEE0C5)))
        .setBackground(const Color(0xFF242424));
  }
}

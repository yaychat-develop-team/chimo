import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/knight.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';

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
            SizedBox(height: 20.w),
            GestureDetector(
              onTap: Get.back,
              child: Chimo.image(AppAssets.peerageClose, width: 24, height: 24),
            ),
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
    return Container(
      width: 240,
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFEE0C5)),
        color: const Color(0xFF242424),
      ),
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
                            Container(
                              width: 208,
                              height: 150,
                              color: AppColors.black.withValues(alpha: 0.5),
                              alignment: Alignment.center,
                              child: const Text(
                                'Locked',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 14),
                Text(
                  item.shortMessage,
                  style: const TextStyle(
                    color: Color(0xFFF6CBA8),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.contentMessage,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF898989), fontSize: 12),
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            color: AppColors.white.withValues(alpha: 0.05),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Text(
              item.activeMinLevelMessage,
              textAlign: TextAlign.center,
              style: TextStyle(color: const Color(0xFFF6CBA8).withValues(alpha: 0.5), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:typed_data';

import 'package:chimo/common/constants/app_assets.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 相册面板：4 列网格（第一格是相机）+ 底部一行（预览 / 系统相册 / 原图 / 发送）。
///
/// 连同两个格子（相机格、照片格）逐字节相同，唯一的差别是私聊那份多一行
/// `// 相机格 + 相册照片。` 的注释。所以这里**没有样式包**：真的没有可差的东西，
/// 硬造一个 `ChatPhotoPanelStyle` 只会让下一个人以为两边有区别。
///
/// 取数、权限、选中顺序、发送都在 `ChatInputBarState` 里，这里只画 + 回调；
/// 选完图之后的落盘走 `MediaPicker`，iOS PHPicker 临时文件那条坑（选完图等几秒
/// 再发会失败）记在 `core/utils/media_picker.dart` 的 `persistToSandbox` 上，
class ChatPhotoPanel extends StatelessWidget {
  const ChatPhotoPanel({
    super.key,
    required this.photos,
    required this.selected,
    required this.originalPhoto,
    required this.loading,
    required this.error,
    required this.bottomInset,
    required this.onTogglePhoto,
    required this.onCamera,
    required this.onPreview,
    required this.onAlbum,
    required this.onToggleOriginal,
    required this.onSend,
    required this.onRetry,
  });

  final List<AssetEntity> photos;

  /// 选择顺序（[photos] 里的下标），格子右上角那个序号就是它的位置 + 1。
  final List<int> selected;
  final bool originalPhoto;
  final bool loading;

  /// 非空 = 没拿到相册（多数是权限没给）：画文案 + 重试 + 去系统相册，不白屏。
  final String? error;
  final double bottomInset;
  final ValueChanged<int> onTogglePhoto;
  final VoidCallback onCamera;
  final VoidCallback onPreview;
  final VoidCallback onAlbum;
  final VoidCallback onToggleOriginal;
  final VoidCallback onSend;
  final VoidCallback onRetry;

  static const Color _green = AppColors.green00F875;

  @override
  Widget build(BuildContext context) {
    final hasSelection = selected.isNotEmpty;
    // 相机格 + 相册照片。
    final itemCount = photos.length + 1;

    return Column(
      children: [
        Expanded(
          child: loading
              ? const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : error != null && photos.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CMText.text(
                          error!,
                        ).setSpSize(13).setColor(AppColors.gray8A8A8A).setTextAlign(.center),
                        10.vGap,
                        CmButton(
                          CMText.text(
                            'Retry',
                          ).setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
                          padding: const EdgeInsets.all(12),
                          onTap: onRetry,
                        ),
                        CmButton(
                          CMText.text(
                            'Open system album',
                          ).setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
                          padding: const EdgeInsets.all(12),
                          onTap: onAlbum,
                        ),
                      ],
                    ),
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _CameraCell(onTap: onCamera);
                    }
                    final photoIndex = index - 1;
                    final order = selected.indexOf(photoIndex);
                    return _AlbumPhotoCell(
                      entity: photos[photoIndex],
                      order: order < 0 ? null : order + 1,
                      onTap: () => onTogglePhoto(photoIndex),
                    );
                  },
                ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 8 + bottomInset),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                CmWidget(
                  child: CMText.text('Preview')
                      .setSpSize(12)
                      .setWeight(.w500)
                      .setColor(hasSelection ? AppColors.black111111 : AppColors.grayB0B0B0),
                ).setOnTap(hasSelection ? onPreview : null),
                12.hGap,
                CmWidget().setSize(width: 1, height: 14).setBackground(AppColors.grayD5D5D5),
                12.hGap,
                CmWidget(
                  child: CMText.text(
                    'Album',
                  ).setSpSize(12).setWeight(.w500).setColor(AppColors.black111111),
                ).setOnTap(onAlbum),
                14.hGap,
                CmWidget(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chimo.image(AppAssets.agreeCheckedBlack, width: 18, height: 18),
                      6.hGap,
                      CMText.text(
                        'Original Photo',
                      ).setSpSize(12).setWeight(.w400).setColor(AppColors.black111111),
                    ],
                  ),
                ).setOnTap(onToggleOriginal),
                const Spacer(),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: hasSelection ? 1 : 0.45,
                  child:
                      CmWidget(
                            child: CMText.text(
                              hasSelection ? 'Send (${selected.length})' : 'Send',
                            ).setSpSize(13).setColor(AppColors.black111111).setWeight(.w600),
                          )
                          .setSize(height: 32)
                          .setPadding(const EdgeInsets.symmetric(horizontal: 16))
                          .setAlignment(Alignment.center)
                          .setBackground(_green)
                          .setRadius(18)
                          .setOnTap(hasSelection ? onSend : null),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CameraCell extends StatelessWidget {
  const _CameraCell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.photo_camera_outlined, size: 28, color: AppColors.gray6E6E6E),
              4.vGap,
              CMText.text(
                'Camera',
              ).setSpSize(11).setWeight(.w500).setColor(AppColors.gray8A8A8A).setHeight(1),
            ],
          ),
        )
        .setBackground(AppColors.grayF0F0F0)
        .setBorder(Border.all(color: AppColors.grayD5D5D5))
        .setOnTap(onTap);
  }
}

class _AlbumPhotoCell extends StatelessWidget {
  const _AlbumPhotoCell({required this.entity, required this.order, required this.onTap});

  final AssetEntity entity;
  final int? order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selected = order != null;

    return CmWidget(
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Uint8List?>(
            future: entity.thumbnailDataWithSize(const ThumbnailSize.square(200), quality: 80),
            builder: (context, snapshot) {
              final bytes = snapshot.data;
              if (bytes == null || bytes.isEmpty) {
                return const ColoredBox(
                  color: AppColors.grayE8E8E8,
                  child: Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    ),
                  ),
                );
              }
              // 请求的是 200×200 方图，格子也是方的，换成 contain 会留白、
              // 换成 fill 会拉伸。
              return AppImage.bytes(bytes, fit: BoxFit.cover);
            },
          ),
          if (selected) const ColoredBox(color: AppColors.green3300F875),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.green00F875 : Colors.black.withValues(alpha: 0.15),
                border: Border.all(
                  color: selected ? AppColors.green00F875 : Colors.white,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? CMText.text('$order').setSpSize(12).setWeight(.w700).setHeight(1)
                  : null,
            ),
          ),
        ],
      ),
    ).setOnTap(onTap);
  }
}

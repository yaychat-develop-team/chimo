import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/heart_link.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/widgets/voice_note_mark.dart';
import '../logic/edit_reveal_card_logic.dart';
import '../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Reveal Card 编辑页。对齐设计图 + joyride `UploadSecretCardPage`（暗色）。
class EditRevealCardPage extends StatefulWidget {
  const EditRevealCardPage({super.key});

  @override
  State<EditRevealCardPage> createState() => _EditRevealCardPageState();
}

class _EditRevealCardPageState extends State<EditRevealCardPage> {
  late final EditRevealCardLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(EditRevealCardLogic());
  }

  @override
  void dispose() {
    if (Get.isRegistered<EditRevealCardLogic>()) {
      Get.delete<EditRevealCardLogic>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black0F0F0F,
      appBar: const AppNavBar(title: 'Reveal Card'),
      body: Obx(() {
        if (logic.loading.value) {
          return const AppLoading();
        }
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  children: [
                    _section(
                      title: 'Video',
                      child: _mediaSlot(
                        item: logic.video.value,
                        statusText: logic.video.value == null
                            ? ''
                            : logic.statusText(logic.video.value!.applyStatus),
                        showPlay: true,
                        onTap: logic.pickVideo,
                        onClear: logic.clearVideo,
                      ),
                    ),
                    12.vGap,
                    _section(
                      title: 'Photo',
                      subtitle: 'For the best experience, please upload a vertical photo.',
                      child: Row(
                        children: [
                          for (var i = 0; i < 2; i++) ...[
                            if (i > 0) 12.hGap,
                            _mediaSlot(
                              item: logic.photos[i],
                              statusText: logic.photos[i] == null
                                  ? ''
                                  : logic.statusText(logic.photos[i]!.applyStatus),
                              onTap: () => logic.pickPhoto(i),
                              onClear: () => logic.clearPhoto(i),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (logic.hasReviewFailed) ...[
                      10.vGap,
                      CmWidget(
                            child: CMText.text(
                              '⚠️ Media review failed. Please re-upload!',
                            ).setSpSize(12).setColor(AppColors.redFD4B4B),
                          )
                          .setSize(width: double.infinity)
                          .setPadding(const EdgeInsets.symmetric(horizontal: 12, vertical: 10))
                          .setBackground(AppColors.redFD4B4B.withValues(alpha: 0.15))
                          .setRadius(10),
                    ],
                    12.vGap,
                    _section(
                      title: 'Voice Note',
                      subtitle: 'Speak up — your voice is your vibe!',
                      child: _voiceRow(logic),
                    ),
                    12.vGap,
                    _section(
                      title: 'Info',
                      child: Column(
                        children: [
                          _infoRow('Status', logic.emotionalState.value, () => _pickStatus(logic)),
                          _infoRow(
                            'Job',
                            logic.occupation.value,
                            () => _pickText(
                              logic,
                              title: 'Job',
                              initial: logic.occupation.value,
                              onDone: logic.applyOccupation,
                            ),
                          ),
                          _infoRow(
                            'Telegram',
                            logic.telegram.value,
                            () => _pickText(
                              logic,
                              title: 'Telegram',
                              initial: logic.telegram.value,
                              onDone: logic.applyTelegram,
                            ),
                          ),
                          _infoRow('Hobbies', logic.hobbiesText, logic.pickHobbies),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: CmWidget(child: CMText.text('Preview').setSpSize(16).setWeight(.w600))
                          .setSize(height: 48)
                          .setAlignment(Alignment.center)
                          .setBorder(Border.all(color: AppColors.green00F875))
                          .setRadius(24)
                          .setOnTap(logic.busy.value ? null : logic.preview),
                    ),
                    12.hGap,
                    Expanded(
                      child:
                          CmWidget(
                                child: CMText.text(
                                  logic.busy.value ? 'Uploading...' : 'Upload',
                                ).setSpSize(16).setWeight(.w700).setColor(AppColors.black),
                              )
                              .setSize(height: 48)
                              .setAlignment(Alignment.center)
                              .setBackground(AppColors.green00F875)
                              .setRadius(24)
                              .setOnTap(logic.busy.value ? null : logic.upload),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _section({required String title, String subtitle = '', required Widget child}) {
    return CmWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CMText.text(title).setSpSize(16).setWeight(.w700),
              if (subtitle.isNotEmpty) ...[
                6.vGap,
                CMText.text(subtitle).setSpSize(12).setColor(AppColors.white50),
              ],
              12.vGap,
              child,
            ],
          ),
        )
        .setSize(width: double.infinity)
        .setPadding(const EdgeInsets.all(16))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(16);
  }

  Widget _mediaSlot({
    required MediaItem? item,
    required String statusText,
    required VoidCallback onTap,
    required VoidCallback onClear,
    bool showPlay = false,
  }) {
    final filled = item != null && item.url.isNotEmpty;
    // 视频必须用 cover；url 是 mp4，不能当图片。对齐 oumi `item.hasCover() ? cover : url`。
    final cover = !filled
        ? ''
        : (item.cover.trim().isNotEmpty ? item.cover : (showPlay ? '' : item.url));
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 90,
            height: 120,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.white8,
              borderRadius: BorderRadius.circular(12),
              border: filled
                  ? null
                  : Border.all(color: AppColors.white20, style: BorderStyle.solid),
            ),
            child: filled
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      if (cover.isNotEmpty)
                        Chimo.image(cover, fit: BoxFit.cover, fallbackAsset: AppAssets.avatarPlace)
                      else
                        const ColoredBox(color: AppColors.black2A2A2A),
                      if (statusText.isNotEmpty)
                        Align(
                          alignment: Alignment.topCenter,
                          child:
                              CmWidget(
                                    child: CMText.text(statusText)
                                        .setSpSize(10)
                                        .setWeight(.w600)
                                        .setColor(
                                          statusText == 'Review failed'
                                              ? AppColors.redFD4B4B
                                              : AppColors.yellowFDE42B,
                                        ),
                                  )
                                  .setSize(width: double.infinity, height: 20)
                                  .setAlignment(Alignment.center)
                                  .setBackground(AppColors.black60),
                        ),
                      if (showPlay || (item.duration > 0))
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            height: 22,
                            width: double.infinity,
                            padding: const EdgeInsets.only(right: 6),
                            alignment: Alignment.centerRight,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [AppColors.transparent, AppColors.black60],
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 14,
                                  color: AppColors.white,
                                ),
                                if (item.duration > 0)
                                  CMText.text(_fmt(item.duration)).setSpSize(10),
                              ],
                            ),
                          ),
                        ),
                    ],
                  )
                : const Center(child: Icon(Icons.add, size: 32, color: AppColors.white50)),
          ),
          if (filled)
            Positioned(
              right: -6,
              top: -6,
              child: GestureDetector(
                onTap: onClear,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: AppColors.redFD4B4B,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 12, color: AppColors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _voiceRow(EditRevealCardLogic logic) {
    final item = logic.audio.value;
    final filled = item != null && item.url.isNotEmpty;
    return CmWidget(
      child: Row(
        children: [
          if (filled) ...[
            VoiceNoteMark(
              duration: item.duration,
              height: 36,
              borderRadius: 18,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            const Spacer(),
          ] else
            Expanded(child: CMText.text('Tap to record').setSpSize(13).setColor(AppColors.white50)),
          const Icon(Icons.chevron_right, color: AppColors.white50),
        ],
      ),
    ).setOnTap(logic.recordVoice);
  }

  Widget _infoRow(String title, String value, VoidCallback onTap) {
    final empty = value.trim().isEmpty;
    return CmWidget(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            CMText.text(title).setSpSize(14).setColor(AppColors.white50),
            const Spacer(),
            CMText.text(
              empty ? 'To be filled' : value,
            ).setSpSize(14).setWeight(.w500).setColor(empty ? AppColors.white36 : AppColors.white),
            4.hGap,
            const Icon(Icons.chevron_right, color: AppColors.white50, size: 18),
          ],
        ),
      ),
    ).setOnTap(onTap);
  }

  Future<void> _pickStatus(EditRevealCardLogic logic) async {
    final selected = await Get.bottomSheet<String>(
      SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.black1C1C1E,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CMText.text('Status').setSpSize(16).setWeight(.w700),
              12.vGap,
              for (final option in EditRevealCardLogic.statusOptions)
                ListTile(
                  title: CMText.text(option),
                  trailing: option == logic.emotionalState.value
                      ? const Icon(Icons.check, color: AppColors.green00F875)
                      : null,
                  onTap: () => Get.back(result: option),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected != null) logic.applyStatus(selected);
  }

  Future<void> _pickText(
    EditRevealCardLogic logic, {
    required String title,
    required String initial,
    required Future<void> Function(String) onDone,
  }) async {
    final controller = TextEditingController(text: initial);
    final result = await Get.bottomSheet<String>(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(Get.context!).bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.black1C1C1E,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CMText.text(title).setSpSize(16).setWeight(.w700),
                12.vGap,
                TextField(
                  controller: controller,
                  autofocus: true,
                  style: const TextStyle(color: AppColors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.white8,
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                16.vGap,
                CmWidget(
                      child: CMText.text(
                        'Confirm',
                      ).setSpSize(16).setWeight(.w700).setColor(AppColors.black),
                    )
                    .setSize(height: 48)
                    .setAlignment(Alignment.center)
                    .setBackground(AppColors.green00F875)
                    .setRadius(24)
                    .setOnTap(() => Get.back(result: controller.text)),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
    if (result != null) await onDone(result);
  }

  String _fmt(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

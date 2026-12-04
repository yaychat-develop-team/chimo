import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:focus_on_it/focus_on_it.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/utils/app_audio_playback.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/app_log.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../app/auth/onboarding_state.dart';
import '../../../common/extensions/wire_view.dart';
import 'album_photo_viewer_page.dart';
import '../logic/edit_profile_logic.dart';
import 'widgets/photo_pick_sheet.dart';
import '../../../common/utils/time_fmt.dart';
import '../../../common/utils/zodiac.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 编辑资料页（forya MineDataEditPage）。进入后自行拉资料，不接收外部 seed。
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, this.fromOnboarding = false});

  /// 邮箱注册引导里进来：保存后回首页而不是 pop。
  final bool fromOnboarding;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final EditProfileLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(EditProfileLogic(fromOnboarding: widget.fromOnboarding));
  }

  @override
  void dispose() {
    if (Get.isRegistered<EditProfileLogic>()) {
      Get.delete<EditProfileLogic>();
    }
    super.dispose();
  }

  void _toast(BuildContext context, String message, {required bool ok}) {
    AppToast.error(message);
  }

  /// logic 的方法把「要不要提示、提示什么」返回上来，这里统一弹。
  Future<void> _run(BuildContext context, Future<PersistOutcome?> Function() action) async {
    final outcome = await action();
    if (outcome == null || !context.mounted) return;
    _toast(context, outcome.message, ok: outcome.ok);
  }

  /// 离开页面：引导流程回首页，普通流程带结果 pop。
  void _leave(BuildContext context) {
    if (logic.fromOnboarding) {
      OnboardingState.finishToHome(context);
      return;
    }
    AppJumper.back(result: logic.buildResult());
  }

  Future<void> _save(BuildContext context) async {
    final outcome = await logic.save();
    if (!context.mounted) return;
    final message = outcome.message;
    if (message != null) _toast(context, message, ok: false);
    if (outcome.saved) _leave(context);
  }

  Future<void> _openAvatar() async {
    await logic.openAvatar(avatarAsset: AppAssets.avatarPlace);
  }

  /// 底部弹层要 BuildContext。选完来源后的挑图、落盘和上传在 Logic。
  Future<void> _pickAlbumPhoto(BuildContext context) async {
    final action = await showPhotoPickSheet(context);
    if (action == null || !context.mounted) return;
    await _run(
      context,
      () => logic.pickAlbumPhoto(fromCamera: action == PhotoPickAction.takePhoto),
    );
  }

  Future<void> _openGender(BuildContext context) async {
    final result = await AppBottomSheet.show<String>(
      isScrollControlled: true,
      child: _GenderPickerSheet(initialGender: logic.gender.value),
    );
    if (result == null || !context.mounted) return;
    await _run(context, () => logic.applyGender(result));
  }

  Future<void> _openBirthday(BuildContext context) async {
    var temp = logic.birthdayInitial;
    final now = DateTime.now();

    final picked = await AppBottomSheet.show<DateTime>(
      backgroundColor: AppColors.black1C1C1E,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 320,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    CmButton(
                      CMText.text('Cancel', style: CMText.field),
                      padding: const EdgeInsets.all(12),
                      onTap: AppJumper.back,
                    ),
                    const Spacer(),
                    CmButton(
                      CMText.text(
                        'Done',
                      ).setSpSize(16).setWeight(.w600).setColor(AppColors.green1BBA77),
                      padding: const EdgeInsets.all(12),
                      onTap: () => AppJumper.back(result: temp),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoTheme(
                  data: const CupertinoThemeData(
                    brightness: Brightness.dark,
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: temp,
                    maximumDate: now,
                    minimumDate: DateTime(1920, 1, 1),
                    onDateTimeChanged: (value) => temp = value,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    await _run(context, () => logic.applyBirthday(picked));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: false,
      // 手势返回被拦住 → 由代码带着结果退。
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _leave(context);
      },
      child: FocusOnIt(
        onFocus: logic.onPageFocused,
        child: Obx(() {
          if (logic.loading.value && logic.nickname.value.isEmpty) {
            return AppScaffold(
              backgroundColor: AppColors.black111111,
              appBar: _EditProfileAppBar(
                onBack: () => _leave(context),
                completionPercent: 0,
                onSkip: logic.fromOnboarding ? () => OnboardingState.finishToHome(context) : null,
              ),
              body: const AppLoading(),
            );
          }
          final profile = logic.profile.value;
          final signature = logic.signature.value;
          return AppScaffold(
            backgroundColor: AppColors.black111111,
            appBar: _EditProfileAppBar(
              onBack: () => _leave(context),
              completionPercent: logic.completionPercent,
              onSkip: logic.fromOnboarding ? () => OnboardingState.finishToHome(context) : null,
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      _AvatarCard(
                        avatarAsset: AppAssets.avatarPlace,
                        avatarUrl: profile.shownAvatar,
                        underReview: profile.avatarAudit.trim().isNotEmpty,
                        onTap: () => _openAvatar(),
                      ),
                      16.vGap,
                      _PhotoCard(
                        paths: logic.photoPaths.toList(),
                        underReview: logic.photoUnderReview,
                        busy: logic.albumUploading.value,
                        onAdd: () => _pickAlbumPhoto(context),
                        onRemove: (index) => _run(context, () => logic.removeAlbumPhoto(index)),
                        onOpen: (index) {
                          AlbumPhotoViewerPage.open(
                            context,
                            paths: List<String>.from(logic.photoPaths),
                            initialIndex: index,
                          );
                        },
                      ),
                      16.vGap,
                      _PromptCard(
                        title: 'My Signature',
                        hint: signature.isEmpty
                            ? "Don't be shy! Drop a fun line about yourself!"
                            : signature,
                        hintAsValue: signature.isNotEmpty,
                        onTap: () => _run(context, logic.openSignature),
                      ),
                      16.vGap,
                      _VoiceNoteCard(
                        seconds: logic.voiceSeconds.value,
                        source: logic.voiceUrl.value,
                        onTap: () => _run(context, logic.openVoiceNote),
                        onDelete: () => _run(context, logic.deleteVoiceNote),
                      ),
                      16.vGap,
                      _TagsCard(
                        tags: logic.tags.toList(),
                        onTap: () => _run(context, logic.openTags),
                      ),
                      16.vGap,
                      _BasicInfoCard(
                        nickname: logic.nickname.value,
                        gender: logic.genderLabel,
                        birthday: logic.birthday.value,
                        height: logic.height.value,
                        weight: logic.weight.value,
                        onNicknameTap: () => _run(context, logic.openNickname),
                        onGenderTap: () => _openGender(context),
                        onBirthdayTap: () => _openBirthday(context),
                        onHeightTap: () => _run(context, logic.openHeight),
                        onWeightTap: () => _run(context, logic.openWeight),
                      ),
                    ],
                  ),
                ),
                if (logic.fromOnboarding)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottom),
                    child: CmButton(
                      CMText.text(
                        'Save',
                      ).setSize(14).setWeight(.w600).setColor(AppColors.black1C1C1E),
                      height: 48,
                      width: double.infinity,
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(24),
                      enabled: !logic.saving.value,
                      onTap: () => _save(context),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _EditProfileAppBar extends StatelessWidget {
  const _EditProfileAppBar({required this.onBack, required this.completionPercent, this.onSkip});

  final VoidCallback onBack;
  final int completionPercent;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppBackButton(onBack: onBack),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CMText.text('Edit Profile').setStyle(CMText.buttonTitle),
                8.hGap,
                CmWidget(
                      child: CMText.text(
                        '$completionPercent%',
                      ).setSpSize(12).setWeight(.w700).setColor(Colors.black).setHeight(1.1),
                    )
                    .setPadding(const EdgeInsets.symmetric(horizontal: 8, vertical: 3))
                    .setBackground(Colors.white)
                    .setRadius(20),
              ],
            ),
            if (onSkip != null)
              Align(
                alignment: Alignment.centerRight,
                child: CmButton(
                  CMText.text('Skip').setSize(14).setWeight(.w500).setColor(AppColors.gray9A9A9A),
                  onTap: onSkip,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return Chimo.image(AppAssets.mineArrow, width: 5, height: 8, color: AppColors.gray8A8A8A);
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child, this.onTap, this.padding});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return CmWidget(child: child)
        .setPadding(padding ?? const EdgeInsets.fromLTRB(14, 14, 14, 14))
        .setBackground(AppColors.black1C1C1E)
        .setRadius(16)
        .setOnTap(onTap);
  }
}

class _AvatarCard extends StatelessWidget {
  const _AvatarCard({
    required this.avatarAsset,
    required this.onTap,
    this.avatarUrl,
    this.underReview = false,
  });

  final String avatarAsset;
  final String? avatarUrl;
  final bool underReview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: SizedBox(
        height: 96,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Chimo.image(
                      avatarUrl,
                      fallbackAsset: avatarAsset,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      fadeIn: Duration.zero,
                    ),
                    if (underReview)
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: ColoredBox(
                          color: AppColors.black60,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: CMText.text('Under review')
                                .setSpSize(10)
                                .setWeight(.w400)
                                .setColor(AppColors.yellowFDF652)
                                .setTextAlign(.center),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            12.hGap,
            Expanded(child: CMText.text('My Profile Picture', style: CMText.label)),
            CMText.text('Edit').setSpSize(14).setWeight(.w400).setColor(AppColors.gray8A8A8A),
            6.hGap,
            const _Chevron(),
          ],
        ),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.paths,
    required this.onAdd,
    required this.onRemove,
    required this.onOpen,
    required this.underReview,
    this.busy = false,
  });

  final List<String> paths;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final ValueChanged<int> onOpen;
  final bool Function(String path) underReview;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final count = paths.length;
    final canAdd = !busy && count < EditProfileLogic.maxPhotos;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CMText.text('My Photos ($count/${EditProfileLogic.maxPhotos})', style: CMText.label),
          12.vGap,
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (canAdd)
                CmWidget(child: const Icon(Icons.add_rounded, color: Colors.white, size: 28))
                    .setSize(width: 98, height: 98)
                    .setBackground(AppColors.black2A2A2A)
                    .setRadius(12)
                    .setOnTap(onAdd),
              ...paths.indexed.map((entry) {
                final (index, path) = entry;
                return _PhotoThumb(
                  path: path,
                  underReview: underReview(path),
                  onTap: () => onOpen(index),
                  onRemove: () => onRemove(index),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({
    required this.path,
    required this.onTap,
    required this.onRemove,
    this.underReview = false,
  });

  final String path;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final bool underReview;

  @override
  Widget build(BuildContext context) {
    // path 可能是本地绝对路径、完整 URL，或接口返回的 CDN 相对 key
    // （`/upload/xxx.jpg`）。三种都由 AppImage 分辨，CDN 域名已在 main() 注入。
    return Stack(
      children: [
        CmWidget(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Chimo.image(
              path,
              width: 98,
              height: 98,
              fit: BoxFit.cover,
              error: CmWidget(child: const Icon(Icons.broken_image_outlined, color: Colors.white54))
                  .setSize(width: 98, height: 98)
                  .setBackground(AppColors.black2A2A2A)
                  .setAlignment(Alignment.center),
            ),
          ),
        ).setOnTap(onTap),
        if (underReview)
          Positioned(
            left: 4,
            right: 4,
            bottom: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.black50,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
                child: CMText.text('Under review')
                    .setSpSize(10)
                    .setWeight(.w400)
                    .setColor(AppColors.yellowFDF652)
                    .setTextAlign(.center),
              ),
            ),
          ),
        if (!underReview)
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(color: AppColors.black80, shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({
    required this.title,
    required this.hint,
    this.onTap,
    this.hintAsValue = false,
  });

  final String title;
  final String hint;
  final VoidCallback? onTap;
  final bool hintAsValue;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      onTap: onTap ?? () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: CMText.text(title, style: CMText.label)),
              const _Chevron(),
            ],
          ),
          12.vGap,
          CMText.text(hint)
              .setSpSize(13)
              .setWeight(.w400)
              .setColor(hintAsValue ? AppColors.grayB0B0B0 : AppColors.gray8A8A8A)
              .setHeight(20 / 13)
              .setMaxLines(4)
              .setOverflow(.ellipsis),
        ],
      ),
    );
  }
}

class _VoiceNoteCard extends StatefulWidget {
  const _VoiceNoteCard({
    required this.seconds,
    required this.onTap,
    required this.onDelete,
    this.source,
  });

  final int? seconds;

  /// Remote URL or local file path for playback.
  final String? source;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_VoiceNoteCard> createState() => _VoiceNoteCardState();
}

class _VoiceNoteCardState extends State<_VoiceNoteCard> {
  bool _playing = false;
  int _remaining = 0;
  Timer? _playTimer;
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;

  @override
  void initState() {
    super.initState();
    _completeSub = _player.onPlayerComplete.listen((_) {
      _stopPlay(resetOnly: true);
    });
  }

  @override
  void didUpdateWidget(covariant _VoiceNoteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seconds != widget.seconds || oldWidget.source != widget.source) {
      _stopPlay();
    }
  }

  @override
  void dispose() {
    AppVoiceExclusive.release(_exclusiveStop);
    _playTimer?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  void _exclusiveStop() {
    _stopPlay();
  }

  Future<void> _stopPlay({bool resetOnly = false}) async {
    _playTimer?.cancel();
    _playTimer = null;
    AppVoiceExclusive.release(_exclusiveStop);
    if (!resetOnly) {
      try {
        await _player.stop();
      } catch (_) {
        // 播放器已经停了 / 已释放：忽略。
      }
    }
    if (!mounted) {
      _playing = false;
      _remaining = 0;
      return;
    }
    setState(() {
      _playing = false;
      _remaining = 0;
    });
  }

  Future<void> _togglePlay() async {
    final seconds = widget.seconds;
    final source = (widget.source ?? '').trim();
    if (seconds == null || seconds <= 0 || source.isEmpty) return;
    if (_playing) {
      await _stopPlay();
      return;
    }
    try {
      AppVoiceExclusive.claim(_exclusiveStop);
      await AppAudioPlayback.play(_player, source);
      if (!mounted) return;
      setState(() {
        _playing = true;
        _remaining = seconds;
      });
      _playTimer?.cancel();
      _playTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_remaining <= 1) {
          timer.cancel();
          _playTimer = null;
          _stopPlay();
          return;
        }
        setState(() => _remaining -= 1);
      });
    } catch (error) {
      AppLog.w('Edit voice play failed', error: error);
      AppVoiceExclusive.release(_exclusiveStop);
      if (!mounted) return;
      AppToast.error('Playback failed: $error');
    }
  }

  Future<void> _onDelete() async {
    await _stopPlay();
    widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = widget.seconds;
    final hasVoice = seconds != null && seconds > 0;
    final displaySeconds = _playing ? _remaining : (seconds ?? 0);

    return _SectionCard(
      onTap: hasVoice ? null : widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CmWidget(
            child: Row(
              children: [
                Expanded(child: CMText.text('Voice Note', style: CMText.label)),
                _Chevron(),
              ],
            ),
          ).setOnTap(widget.onTap),
          12.vGap,
          if (!hasVoice)
            CmWidget(
              child: CMText.text(
                'Speak up — your voice is your vibe!',
              ).setSpSize(13).setWeight(.w400).setColor(AppColors.gray8A8A8A).setHeight(20 / 13),
            ).setOnTap(widget.onTap)
          else
            Row(
              children: [
                CmWidget(
                      child: Row(
                        children: [
                          Chimo.image(
                            _playing ? AppAssets.voicePauseIcon : AppAssets.voicePlayIcon,
                            width: 18,
                            height: 18,
                          ),
                          6.hGap,
                          Expanded(
                            child: SizedBox(
                              height: 14,
                              child: _playing
                                  ? Chimo.image(
                                      AppAssets.voiceWaveAnim,
                                      fit: BoxFit.contain,
                                      alignment: Alignment.centerLeft,
                                    )
                                  : Chimo.image(
                                      AppAssets.voiceWaveLine,
                                      height: 10,
                                      fit: BoxFit.contain,
                                      color: Colors.white70,
                                    ),
                            ),
                          ),
                          6.hGap,
                          CMText.text(
                            '$displaySeconds"',
                          ).setSpSize(13).setWeight(.w600).setColor(Colors.white54),
                        ],
                      ),
                    )
                    .setSize(width: 140, height: 32)
                    .setPadding(const EdgeInsets.symmetric(horizontal: 10))
                    .setAlignment(Alignment.center)
                    .setBackground(AppColors.yellow1FFDF652)
                    .setRadius(16)
                    .setOnTap(() => _togglePlay()),
                const Spacer(),
                CmWidget(
                  child: Chimo.image(
                    AppAssets.voiceDeleteIcon,
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                ).setOnTap(() => _onDelete()),
              ],
            ),
        ],
      ),
    );
  }
}

class _TagsCard extends StatelessWidget {
  const _TagsCard({required this.tags, required this.onTap});

  final List<String> tags;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: CMText.text('My Tags', style: CMText.label)),
              _Chevron(),
            ],
          ),
          12.vGap,
          if (tags.isEmpty)
            CMText.text(
              'Pick tags to find like-minded friends!',
            ).setSpSize(13).setWeight(.w400).setColor(AppColors.gray8A8A8A).setHeight(20 / 13)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags.map((tag) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.black2A2A2A,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    child: CMText.text(tag).setSpSize(12).setWeight(.w500).setHeight(1.2),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _BasicInfoCard extends StatelessWidget {
  const _BasicInfoCard({
    required this.nickname,
    required this.gender,
    required this.birthday,
    this.height,
    this.weight,
    this.onNicknameTap,
    this.onGenderTap,
    this.onBirthdayTap,
    this.onHeightTap,
    this.onWeightTap,
  });

  final String nickname;
  final String gender;
  final String birthday;
  final int? height;
  final int? weight;
  final VoidCallback? onNicknameTap;
  final VoidCallback? onGenderTap;
  final VoidCallback? onBirthdayTap;
  final VoidCallback? onHeightTap;
  final VoidCallback? onWeightTap;

  String get _birthdayDisplay {
    final parsed = Zodiac.parseBirthday(birthday);
    if (parsed == null) return birthday.trim();
    return TimeFmt.slashDate(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CMText.text('My Basic Info', style: CMText.label),
          12.vGap,
          _InfoRow(label: 'NickName', value: nickname, onTap: onNicknameTap),
          _InfoRow(label: 'Gender', value: gender, onTap: onGenderTap),
          _InfoRow(label: 'Birthday', value: _birthdayDisplay, onTap: onBirthdayTap),
          _InfoRow(
            label: 'Height',
            value: height == null ? '' : '${height}Inch',
            onTap: onHeightTap,
          ),
          _InfoRow(
            label: 'Weight',
            value: weight == null ? '' : '${weight}Ib',
            showDivider: false,
            onTap: onWeightTap,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.showDivider = true, this.onTap});

  final String label;
  final String value;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CmWidget(
          child: Row(
            children: [
              CMText.text(label).setSpSize(14).setWeight(.w400),
              Expanded(
                child: CMText.text(value)
                    .setSpSize(14)
                    .setWeight(.w400)
                    .setMaxLines(1)
                    .setTextAlign(.right)
                    .setOverflow(.ellipsis),
              ),
              6.hGap,
              const _Chevron(),
            ],
          ),
        ).setSize(height: 52).setOnTap(onTap ?? () {}),
        if (showDivider) const Divider(height: 1, thickness: 1, color: AppColors.black2A2A2A),
      ],
    );
  }
}

class _GenderPickerSheet extends StatefulWidget {
  const _GenderPickerSheet({required this.initialGender});

  final String initialGender;

  @override
  State<_GenderPickerSheet> createState() => _GenderPickerSheetState();
}

class _GenderPickerSheetState extends State<_GenderPickerSheet> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = genderDisplayLabel(widget.initialGender);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.black1C1C1E,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(16, 24, 16, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 32,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CMText.text('Gender').setSpSize(16).setWeight(.w600),
                Align(
                  alignment: Alignment.centerRight,
                  child:
                      CmWidget(
                            child: CMText.text(
                              'Save',
                            ).setSpSize(14).setWeight(.w600).setColor(AppColors.green00F875),
                          )
                          .setPadding(const EdgeInsets.all(4))
                          .setOnTap(() => AppJumper.back(result: _selected)),
                ),
              ],
            ),
          ),
          28.vGap,
          Row(
            children: [
              Expanded(
                child: _GenderOption(
                  label: 'Male',
                  iconAsset: AppAssets.genderMan,
                  selected: _selected == 'Male',
                  onTap: () => setState(() => _selected = 'Male'),
                ),
              ),
              15.hGap,
              Expanded(
                child: _GenderOption(
                  label: 'Female',
                  iconAsset: AppAssets.genderWoman,
                  selected: _selected == 'Female',
                  onTap: () => setState(() => _selected = 'Female'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Chimo.image(iconAsset, width: 16, height: 16),
              8.hGap,
              CMText.text(label, style: CMText.field),
            ],
          ),
        )
        .setSize(height: 54)
        .setBackground(selected ? AppColors.green2E2E16 : AppColors.black2A2A2A)
        .setRadius(27)
        .setBorder(
          Border.all(color: selected ? AppColors.green00F875 : Colors.transparent, width: 1.5),
        )
        .setOnTap(onTap);
  }
}

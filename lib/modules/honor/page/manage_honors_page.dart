import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/honor.pb.dart';
import '../../../common/models/server_client/user.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/zodiac.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/honor_display.dart';
import '../logic/my_honor_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 勋章管理：勾选最多 [MyHonorLogic.maxWearCount] 个佩戴，Save 提交。
class ManageHonorsPage extends StatefulWidget {
  const ManageHonorsPage({super.key, required this.logic});

  final MyHonorLogic logic;

  static Future<void> open(MyHonorLogic logic) {
    return Get.to(() => ManageHonorsPage(logic: logic)) ?? Future.value();
  }

  @override
  State<ManageHonorsPage> createState() => _ManageHonorsPageState();
}

class _ManageHonorsPageState extends State<ManageHonorsPage> {
  late final Set<int> _selected;

  MyHonorLogic get logic => widget.logic;

  @override
  void initState() {
    super.initState();
    _selected = {
      for (final e in logic.activeList)
        if (e.wear) e.hid.toInt(),
    };
  }

  List<HonorItem> get _previewHonors {
    final map = {for (final e in logic.activeList) e.hid.toInt(): e};
    return [
      for (final hid in _selected)
        if (map[hid] != null) map[hid]!,
    ];
  }

  void _toggle(HonorItem item) {
    final hid = item.hid.toInt();
    setState(() {
      if (_selected.contains(hid)) {
        _selected.remove(hid);
        return;
      }
      if (_selected.length >= MyHonorLogic.maxWearCount) {
        AppToast.info('You can equip up to ${MyHonorLogic.maxWearCount} honors');
        return;
      }
      if (!HonorDisplay.isValid(item)) {
        AppToast.info('This honor has expired');
        return;
      }
      _selected.add(hid);
    });
  }

  Future<void> _save() async {
    final err = await logic.applyWearSelection(Set<int>.from(_selected));
    if (!mounted) return;
    if (err != null) {
      AppToast.error(err);
      return;
    }
    AppToast.success('Saved');
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(
        title: 'Manage Honors',
        titleStyle: const TextStyle(
          color: AppColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: AppColors.black,
      body: Obx(() {
        final items = logic.activeList.toList(growable: false);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _PreviewCard(profile: logic.profile.value, honors: _previewHonors),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 10),
              child: CMText.text('My Honors').setSpSize(16).setWeight(.w700).setHeight(1.2),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: CMText.text(
                        'No Honors Yet',
                      ).setSpSize(15).setColor(AppColors.gray9A9A9A),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.82,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final selected = _selected.contains(item.hid.toInt());
                        return _ManageTile(
                          item: item,
                          selected: selected,
                          onTap: () => _toggle(item),
                        );
                      },
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Obx(() {
                  final busy = logic.wearing.value;
                  return CmButton(
                    busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.black,
                            ),
                          )
                        : CMText.text(
                            'Save',
                          ).setSpSize(17).setWeight(.w700).setColor(AppColors.black),
                    width: double.infinity,
                    height: 52,
                    background: busy ? AppColors.green00FEA8.withValues(alpha: 0.4) : null,
                    gradient: busy
                        ? null
                        : const LinearGradient(
                            colors: [AppColors.green00F875, AppColors.green00FEA8],
                          ),
                    borderRadius: BorderRadius.circular(28),
                    onTap: busy ? null : _save,
                  );
                }),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.profile, required this.honors});

  final User? profile;
  final List<HonorItem> honors;

  Future<void> _copyId(BuildContext context, String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    AppToast.info('Saved to the clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final user = profile;
    final name = (user?.nickname.trim().isNotEmpty == true) ? user!.nickname : 'User';
    final avatar = user?.shownAvatar ?? '';
    final id = user?.uid ?? '';
    final zodiac = (user?.birthday.trim().isNotEmpty == true)
        ? Zodiac.fromBirthday(user!.birthday)
        : '';
    final zodiacLabel = Zodiac.chipLabel(zodiac);
    final bio = (user?.personalSignature.trim().isNotEmpty == true)
        ? user!.personalSignature.trim()
        : 'No personal signature yet.';
    final vipIcon = user?.vipSmallIcon;
    final vipLevel = user?.vipLevel ?? 0;
    final showGender = user?.genderKnown == true;
    final age = user?.age ?? 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        image: Chimo.decorationImage(AppAssets.recordBg),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white18, width: 1.5),
                ),
                child: ClipOval(
                  child: Chimo.image(
                    avatar,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    fallbackAsset: AppAssets.avatarPlace,
                    fadeIn: Duration.zero,
                  ),
                ),
              ),
              10.hGap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CMText.text(name)
                        .setSpSize(17)
                        .setWeight(.w700)
                        .setHeight(1.2)
                        .setMaxLines(1)
                        .setOverflow(.ellipsis),
                    4.vGap,
                    CmWidget(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CMText.text(
                            'ID:$id',
                          ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray9A9A9A),
                          if (id.isNotEmpty) ...[
                            4.hGap,
                            Chimo.image(
                              AppAssets.mineCopy,
                              width: 10,
                              height: 10,
                              color: AppColors.gray9A9A9A,
                            ),
                          ],
                        ],
                      ),
                    ).setOnTap(id.isEmpty ? null : () => _copyId(context, id)),
                    8.vGap,
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (zodiacLabel.isNotEmpty)
                          _Chip(
                            child: CMText.text(
                              zodiacLabel,
                            ).setSpSize(10).setWeight(.w500).setHeight(1),
                          ),
                        if (showGender)
                          _Chip(
                            height: 16,
                            padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                            background: (user?.male ?? true)
                                ? AppColors.blue0091FF
                                : AppColors.pinkFF5BA8,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Chimo.image(
                                  (user?.male ?? true)
                                      ? AppAssets.genderMan
                                      : AppAssets.genderWoman,
                                  width: 16,
                                  height: 16,
                                ),
                                2.hGap,
                                CMText.text('$age').setSpSize(11).setWeight(.w600).setHeight(1),
                              ],
                            ),
                          ),
                        if ((vipIcon ?? '').trim().isNotEmpty)
                          Chimo.image(
                            vipIcon!.trim(),
                            height: 18,
                            fit: BoxFit.fitHeight,
                            fadeIn: Duration.zero,
                            error: const SizedBox.shrink(),
                          )
                        else if (vipLevel > 0)
                          _Chip(
                            background: const Color(0xFF5B3CC4),
                            child: CMText.text(
                              'Lv.$vipLevel',
                            ).setSpSize(10).setWeight(.w600).setHeight(1),
                          ),
                        ...honors.map(
                          (honor) => Chimo.image(
                            honor.image.trim().isNotEmpty ? honor.image : honor.icon,
                            width: 22,
                            height: 22,
                            fit: BoxFit.contain,
                            fadeIn: Duration.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              CmWidget(
                    child: CMText.text(
                      'Preview',
                    ).setSpSize(11).setWeight(.w500).setColor(AppColors.gray9A9A9A),
                  )
                  .setPadding(const EdgeInsets.symmetric(horizontal: 8, vertical: 3))
                  .setBackground(AppColors.white12)
                  .setRadius(8),
            ],
          ),
          12.vGap,
          CMText.text(
            bio,
          ).setSpSize(13).setWeight(.w400).setHeight(1.35).setMaxLines(3).setOverflow(.ellipsis),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.child,
    this.height = 20,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
    this.background = AppColors.white12,
  });

  final Widget child;
  final double height;
  final EdgeInsetsGeometry padding;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return UnconstrainedBox(
      child: CmWidget(child: child)
          .setSize(height: height)
          .setPadding(padding)
          .setAlignment(Alignment.center)
          .setBackground(background)
          .setRadius(20),
    );
  }
}

class _ManageTile extends StatelessWidget {
  const _ManageTile({required this.item, required this.selected, required this.onTap});

  final HonorItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final image = item.image.trim().isNotEmpty ? item.image : item.icon;
    return CmWidget(
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          alignment: Alignment.center,
                          child: Chimo.image(
                            image,
                            width: 84,
                            height: 84,
                            fit: BoxFit.contain,
                            fadeIn: Duration.zero,
                          ),
                        ),

                        CMText.text(item.name)
                            .setSpSize(12)
                            .setWeight(.w600)
                            .setHeight(1.2)
                            .setMaxLines(1)
                            .setTextAlign(.center)
                            .setOverflow(.ellipsis),
                      ],
                    ),
                    if (selected)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: AppColors.green00FEA8,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 12, color: AppColors.black),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        )
        .setBackground(
          selected ? AppColors.green00FEA8.withValues(alpha: 0.14) : Colors.transparent,
        )
        .setRadius(14)
        .setOnTap(onTap);
  }
}

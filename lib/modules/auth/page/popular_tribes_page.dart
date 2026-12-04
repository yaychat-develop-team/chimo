import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/extensions/wire_view.dart';
import '../../../common/models/server_client/group/group.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_text.dart';
import '../logic/popular_tribes_logic.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 注册流程：按所选行业调用 `/chat/group/listByType`（forya），
/// 未选行业时 typeList 为空表示全部；失败时回退 `/chat/group/list`。
class PopularTribesPage extends StatefulWidget {
  const PopularTribesPage({super.key, this.typeList = ''});

  /// 逗号分隔的行业 type（来自上一页勾选）。
  final String typeList;

  @override
  State<PopularTribesPage> createState() => _PopularTribesPageState();
}

class _PopularTribesPageState extends State<PopularTribesPage> {
  late final PopularTribesLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(PopularTribesLogic(typeList: widget.typeList.trim()));
  }

  @override
  void dispose() {
    Get.delete<PopularTribesLogic>();
    super.dispose();
  }

  Widget _list(List<String> picked) {
    if (logic.loading.value) {
      return const AppLoading();
    }
    final groups = [
      for (final group in logic.groups)
        if (group.gid.trim().isNotEmpty) group,
    ];
    final error = logic.error.value;
    if (error != null && groups.isEmpty) {
      return AppEmptyHolder.error(message: error, onRetry: () => logic.load());
    }
    if (groups.isEmpty) {
      return const AppEmptyHolder.empty(
        message: 'No tribes available',
        icon: AppAssets.friendsEmpty,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const cardW = 150.0;
        const cardH = 105.0;
        const avatarHang = 18.0;
        const tileH = cardH + avatarHang;
        const gapX = 15.0;
        final sidePad = ((constraints.maxWidth - cardW * 2 - gapX) / 2).clamp(12.0, 30.0);
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(sidePad, 8, sidePad, 12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 38,
            crossAxisSpacing: gapX,
            mainAxisExtent: tileH,
          ),
          itemCount: groups.length,
          itemBuilder: (context, index) {
            final group = groups[index];
            return _TribeCard(
              group: group,
              selected: picked.contains(group.gid),
              onTap: () => logic.toggle(group.gid),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Obx(() {
      final picked = logic.selected.toList();
      return AppScaffold(
        backgroundColor: AppColors.black111111,
        appBar: AppNavBar(
          title: "Popular Tribes",
          onBack: () => Get.back(),
          trailing: CmButton(
            CMText.text('Skip').setSize(14).setWeight(.w500).setColor(AppColors.gray9A9A9A),
            enabled: !logic.submitting.value,
            onTap: () => logic.continueHome(),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(30, 16, 30, 16),
              child: CMText.text('Popular Tribes').setSpSize(26).setWeight(.w700).setHeight(1.5),
            ),
            Expanded(child: _list(picked)),
            Padding(
              padding: EdgeInsets.fromLTRB(30, 8, 30, bottom + 16),
              child: CmButton(
                CMText.text(
                  logic.submitting.value ? 'Please wait…' : 'Next Step',
                ).setSize(14).setWeight(.w600).setColor(AppColors.black1C1C1E),
                height: 54,
                width: double.infinity,
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(27),
                onTap: logic.submitting.value ? null : () => logic.continueHome(joinSelected: true),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _TribeCard extends StatelessWidget {
  const _TribeCard({required this.group, required this.selected, required this.onTap});

  final GroupInfo group;
  final bool selected;
  final VoidCallback onTap;

  String get _name {
    final name = group.name.trim();
    return name.isEmpty ? 'Tribe' : name;
  }

  String get _subtitle {
    final type = group.type.trim();
    return type.isNotEmpty ? type : group.desc.trim();
  }

  static const double cardW = 150;
  static const double cardH = 105;
  static const double avatarSize = 60;
  static const double avatarHang = 18;
  static const double checkSize = 20;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: cardW,
        height: cardH + avatarHang,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: avatarHang,
              left: 0,
              width: cardW,
              height: cardH,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: AppColors.black1C1C1E,
                  image: Chimo.decorationImage(AppAssets.homeMyGroupBg, fit: BoxFit.cover),
                ),
              ),
            ),
            Positioned(
              top: avatarHang + 14,
              right: 14,
              child: Container(
                width: checkSize,
                height: checkSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: selected ? AppColors.primaryGradient : null,
                  color: selected ? null : AppColors.black1C1C1E,
                  border: selected ? null : Border.all(color: AppColors.gray5A5A5E, width: 1.5),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 12, color: AppColors.black1C1C1E)
                    : null,
              ),
            ),
            Positioned(
              top: 0,
              left: 16,
              child: Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.black2A2A2A,
                ),
                clipBehavior: Clip.antiAlias,
                child: Chimo.image(
                  group.avatar.trim().isEmpty ? null : group.avatar,
                  fallbackAsset: AppAssets.avatarPlace,
                  fit: BoxFit.cover,
                  fadeIn: Duration.zero,
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 40,
              top: avatarHang + 44,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CMText.text(_name)
                      .setSpSize(14)
                      .setWeight(.w700)
                      .setHeight(23 / 14)
                      .setMaxLines(1)
                      .setOverflow(.ellipsis),
                  4.vGap,
                  CMText.text(_subtitle)
                      .setSpSize(11)
                      .setColor(Colors.white.withValues(alpha: 0.55))
                      .setHeight(18 / 11)
                      .setMaxLines(1)
                      .setOverflow(.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

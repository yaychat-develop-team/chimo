import 'dart:async';

import 'package:chimo/common/widgets/tag_chip.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/models/server_client/user.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/my_tags_logic.dart';
import '../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Tag picker page (forya FriendWishPage): load catalog, save by id.
class MyTagsPage extends StatefulWidget {
  const MyTagsPage({super.key, this.initialSelected = const []});

  /// 已选标签名（由 AppJumper 传入）；只作首帧预填，Controller 会再拉一次目录。
  final List<String> initialSelected;

  @override
  State<MyTagsPage> createState() => _MyTagsPageState();
}

class _MyTagsPageState extends State<MyTagsPage> {
  /// 页面自持 Controller：没有现成实例就自己 put、自己收。
  late final MyTagsLogic logic;
  bool _ownsController = false;

  OverlayEntry? _tipEntry;
  Timer? _tipTimer;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<MyTagsLogic>()) {
      logic = Get.find<MyTagsLogic>();
    } else {
      logic = Get.put(MyTagsLogic(initialSelected: widget.initialSelected));
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _tipEntry?.remove();
    if (_ownsController && Get.isRegistered<MyTagsLogic>()) {
      Get.delete<MyTagsLogic>();
    }
    super.dispose();
  }

  void _onTagTap(MakeFriendLabelRespEntry item) {
    if (!logic.toggle(item)) _showMaxTip();
  }

  void _showMaxTip() {
    _tipTimer?.cancel();
    _tipEntry?.remove();
    _tipEntry = null;

    final overlay = Overlay.of(context);
    _tipEntry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: Center(
          child: Material(
            color: Colors.transparent,
            child:
                CmWidget(
                      child: CMText.text(
                        'You can select up to 6 tags.',
                        style: CMText.label,
                      ).setTextAlign(TextAlign.center),
                    )
                    .setMargin(const EdgeInsets.symmetric(horizontal: 48))
                    .setPadding(const EdgeInsets.symmetric(horizontal: 20, vertical: 14))
                    .setBackground(AppColors.blackE62A2A2A)
                    .setRadius(24),
          ),
        ),
      ),
    );
    overlay.insert(_tipEntry!);
    _tipTimer = Timer(const Duration(seconds: 2), () {
      _tipEntry?.remove();
      _tipEntry = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(
        title: 'My Tags',
        trailing: Obx(() {
          final busy = logic.loading.value || logic.saving.value;
          return CmButton(
            CMText.text(logic.saving.value ? 'Saving…' : 'Confirm')
                .setSpSize(16)
                .setWeight(.w600)
                .setColor(busy ? AppColors.gray6E6E6E : AppColors.green1BBA77),
            padding: const EdgeInsets.all(12),
            onTap: busy ? null : logic.confirm,
          );
        }),
      ),
      body: Obx(_buildBody),
    );
  }

  Widget _buildBody() {
    if (logic.loading.value) {
      return const AppLoading();
    }
    final error = logic.error.value;
    if (error != null) {
      return AppEmptyHolder.error(message: error, onRetry: () => logic.load());
    }
    final catalog = logic.items.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        CMText.text('Build your own tag set').setSpSize(26).setWeight(.w700).setHeight(1.25),
        10.vGap,
        CMText.text('Pick tags to find like-minded friends!', style: CMText.body),
        28.vGap,
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: catalog
              .map(
                (tag) => TagChip.selectable(
                  label: tag.name,
                  selected: logic.selectedIds.contains(tag.id.toInt()),
                  onTap: () => _onTagTap(tag),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/constants/app_links.dart';
import '../../../common/models/server_client/knight.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/peerage_logic.dart';
import '../widgets/peerage_detail_dialog.dart';
import '../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 爵位特权页。对齐 joyride `MineKnightPage`。
class PeeragePage extends StatefulWidget {
  const PeeragePage({super.key, this.initLevel = 0});

  final int initLevel;

  @override
  State<PeeragePage> createState() => _PeeragePageState();
}

class _PeeragePageState extends State<PeeragePage> {
  late final PeerageLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(PeerageLogic(initLevel: widget.initLevel));
  }

  @override
  void dispose() {
    Get.delete<PeerageLogic>(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: const Color(0xFF060603),
      backdrop: Chimo.image(AppAssets.peerageLight, fit: BoxFit.fitWidth),
      appBar: AppNavBar(
        title: 'Peerage Privileges',
        titleStyle: const TextStyle(
          color: AppColors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        trailing: CmButton(
          const Icon(Icons.help_outline, color: AppColors.white, size: 20),
          width: 48,
          height: 48,
          onTap: () => AppJumper.toWeb(url: AppLinks.nobilityHelp, title: 'Peerage'),
        ),
      ),
      body: Obx(_buildBody),
    );
  }

  Widget _buildBody() {
    if (logic.loading.value && logic.levels.isEmpty) {
      return const AppLoading();
    }
    final err = logic.error.value;
    if (err != null && logic.levels.isEmpty) {
      return AppEmptyHolder.error(message: err, onRetry: () => logic.load(reset: true));
    }
    if (logic.levels.isEmpty || logic.tabController == null) {
      return AppEmptyHolder.empty(message: 'No peerage config', icon: AppAssets.friendsEmpty);
    }
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Column(
          children: [
            TabBar(
              controller: logic.tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelPadding: const EdgeInsets.symmetric(horizontal: 15),
              indicator: const BoxDecoration(),
              dividerColor: Colors.transparent,
              labelColor: const Color(0xFFF6CBA8),
              unselectedLabelColor: AppColors.white,
              labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              tabs: [for (final item in logic.levels) Tab(text: item.title)],
            ),
            Expanded(
              child: TabBarView(
                controller: logic.tabController,
                children: [for (final item in logic.levels) _LevelBody(item: item)],
              ),
            ),
            _BottomBar(logic: logic),
          ],
        ),
      ],
    );
  }
}

class _LevelBody extends StatelessWidget {
  const _LevelBody({required this.item});

  final KnightConfigLevelItem item;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Chimo.image(AppAssets.peerageBg, height: 260),
              AppImage.image(item.icon, height: 170, width: 170 / 275 * 350, fit: BoxFit.contain),
              Positioned(
                top: 160,
                child: CmWidget(child: CMText.text(item.conditionMessage).setSpSize(11))
                    .setPadding(const EdgeInsets.symmetric(horizontal: 12, vertical: 2))
                    .setBackground(AppColors.white.withValues(alpha: 0.1))
                    .setRadius(10),
              ),
            ],
          ),
          Container(
            width: Get.width,
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [const Color(0xFFFFE1C6), const Color(0xFF14141E).withValues(alpha: 0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child:
                CmWidget(
                      child: Column(
                        children: [
                          Chimo.image(AppAssets.peerageTitle, width: 224, height: 30),
                          24.vGap,
                          Wrap(
                            runSpacing: 20.w,
                            children: [
                              for (var i = 0; i < item.list.length; i++)
                                CmWidget(
                                  child: _PrivilegeCell(item: item.list[i]),
                                ).setOnTap(() => PeerageDetailDialog.show(item, i)),
                            ],
                          ),
                          12.vGap,
                        ],
                      ),
                    )
                    .setMargin(const EdgeInsets.all(1))
                    .setRadius(12)
                    .setBackground(const Color(0xFF242424)),
          ),
          12.vGap,
        ],
      ),
    );
  }
}

class _PrivilegeCell extends StatelessWidget {
  const _PrivilegeCell({required this.item});

  final KnightPrivilegeItem item;

  @override
  Widget build(BuildContext context) {
    final active = item.privilegeActive;
    return SizedBox(
      width: 150.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: active ? 1 : 0.3,
            child: AppImage.image(item.icon, width: 54.w, height: 54.w),
          ),
          6.vGap,
          Opacity(
            opacity: active ? 1 : 0.5,
            child: CMText.text(item.shortMessage)
                .setSpSize(14)
                .setWeight(.w600)
                .setColor(Color(0xFFF6CBA8))
                .setMaxLines(1)
                .setOverflow(.ellipsis),
          ),
          2.vGap,
          Opacity(
            opacity: active ? 1 : 0.5,
            child: CMText.text(item.descMessage)
                .setSpSize(12)
                .setColor(Color(0xFF898989))
                .setMaxLines(2)
                .setTextAlign(.center)
                .setOverflow(.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.logic});

  final PeerageLogic logic;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF303030),
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          6.vGap,
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: CmWidget(
              child: Row(
                children: [
                  CMText.text('How to Activate ').setSpSize(12).setColor(Color(0xFF898989)),
                  CMText.text('Go Activate').setSpSize(12).setColor(Color(0xFFF6CBA8)),
                  Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFF6CBA8), size: 10),
                ],
              ),
            ).setOnTap(logic.openKnapsack),
          ),
          6.vGap,
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() {
                    return Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Current peerage: ',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(
                            text: logic.peerageTitle.value,
                            style: const TextStyle(
                              color: Color(0xFFF6CBA8),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  4.vGap,
                  Obx(
                    () => CMText.text(
                      logic.bottomDesc.value,
                    ).setSpSize(11).setColor(Color(0xFF898989)),
                  ),
                  10.vGap,
                  GestureDetector(
                    onTap: logic.onBottomTap,
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF7D7B9), Color(0xFFE7B07E)],
                        ),
                      ),
                      child: Obx(
                        () => CMText.text(
                          logic.bottomBtnTitle.value,
                        ).setSpSize(15).setWeight(.w600).setColor(Color(0xFF3E2C1E)),
                      ),
                    ),
                  ),
                  10.vGap,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

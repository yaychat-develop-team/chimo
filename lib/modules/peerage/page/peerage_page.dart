import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/constants/app_links.dart';
import '../../../common/models/server_client/knight.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/peerage_logic.dart';
import '../widgets/peerage_detail_dialog.dart';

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
        trailing: IconButton(
          onPressed: () => AppJumper.toWeb(url: AppLinks.nobilityHelp, title: 'Peerage'),
          icon: const Icon(Icons.help_outline, color: AppColors.white, size: 20),
        ),
      ),
      body: Obx(_buildBody),
    );
  }

  Widget _buildBody() {
    if (logic.loading.value && logic.levels.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFF6CBA8)));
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
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.conditionMessage,
                    style: const TextStyle(color: AppColors.white, fontSize: 11),
                  ),
                ),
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
            child: Container(
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF242424),
              ),
              child: Column(
                children: [
                  Chimo.image(AppAssets.peerageTitle, width: 224, height: 30),
                  SizedBox(height: 24.w),
                  Wrap(
                    runSpacing: 20.w,
                    children: [
                      for (var i = 0; i < item.list.length; i++)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => PeerageDetailDialog.show(item, i),
                          child: _PrivilegeCell(item: item.list[i]),
                        ),
                    ],
                  ),
                  SizedBox(height: 12.w),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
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
          SizedBox(height: 6.w),
          Opacity(
            opacity: active ? 1 : 0.5,
            child: Text(
              item.shortMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFF6CBA8),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Opacity(
            opacity: active ? 1 : 0.5,
            child: Text(
              item.descMessage,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF898989), fontSize: 12),
            ),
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
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: GestureDetector(
              onTap: logic.openKnapsack,
              child: const Row(
                children: [
                  Text(
                    'How to Activate ',
                    style: TextStyle(color: Color(0xFF898989), fontSize: 12),
                  ),
                  Text('Go Activate', style: TextStyle(color: Color(0xFFF6CBA8), fontSize: 12)),
                  Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFF6CBA8), size: 10),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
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
                  const SizedBox(height: 4),
                  Obx(
                    () => Text(
                      logic.bottomDesc.value,
                      style: const TextStyle(color: Color(0xFF898989), fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 10),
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
                        () => Text(
                          logic.bottomBtnTitle.value,
                          style: const TextStyle(
                            color: Color(0xFF3E2C1E),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

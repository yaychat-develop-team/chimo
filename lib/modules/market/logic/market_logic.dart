import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/constants/app_links.dart';
import '../../../common/models/server_client/commodity.pb.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/utils/app_toast.dart';
import '../page/bounty_board_page.dart';
import '../page/goods_history_page.dart';
import '../page/market_board_page.dart';

/// 市集首页。对齐 joyride `MarketPageController`。
class MarketLogic extends GetxController with GetTickerProviderStateMixin {
  MarketLogic({this.defaultType});

  final CommodityType? defaultType;

  final loading = true.obs;
  final tabs = <CommodityTab>[].obs;
  final saleInfos = <BroadcastEvent>[].obs;

  TabController? tabController;

  @override
  void onInit() {
    super.onInit();
    _loadTabs();
    _loadBroadcast();
  }

  @override
  void onClose() {
    tabController?.dispose();
    tabController = null;
    super.onClose();
  }

  void openGoodsHistory() => Get.to(() => const GoodsHistoryPage());

  void openGacha() => AppJumper.toWeb(url: AppLinks.gashapon, title: 'Gacha');

  void openBounty() => Get.to(() => const BountyBoardPage());

  void openForge() => AppToast.info('Coming soon');

  void openBoard() => Get.to(() => const MarketBoardPage());

  void openBroadcast(BroadcastEvent item) {
    if (item.jumpUrl.isNotEmpty) AppJumper.handleScheme(item.jumpUrl);
  }

  Future<void> _loadTabs() async {
    loading.value = true;
    final rsp = await ChimoApis.merch.getMerchTabs();
    if (!rsp.ok || rsp.data == null) {
      tabController?.dispose();
      tabController = null;
      tabs.clear();
      loading.value = false;
      return;
    }
    final list = rsp.data!.list;
    var initIndex = 0;
    if (defaultType != null) {
      final index = list.indexWhere((e) => e.type == defaultType);
      if (index >= 0) initIndex = index;
    }
    tabController?.dispose();
    tabController = list.isEmpty
        ? null
        : TabController(length: list.length, vsync: this, initialIndex: initIndex);
    tabs.assignAll(list);
    loading.value = false;
  }

  Future<void> _loadBroadcast() async {
    final rsp = await ChimoApis.merch.broadList();
    if (rsp.ok && rsp.data != null) {
      saleInfos.assignAll(rsp.data!.items);
    }
  }
}

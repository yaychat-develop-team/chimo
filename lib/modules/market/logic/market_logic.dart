import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/chimo_api.dart';
import '../../../common/models/server_client/commodity.pb.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';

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

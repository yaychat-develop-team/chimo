import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/models/server_client/common/car.pbenum.dart';
import '../../../common/models/server_client/knight.pb.dart';

/// 爵位页。对齐 joyride `MineKnightController`。
class PeerageLogic extends GetxController with GetTickerProviderStateMixin {
  PeerageLogic({this.initLevel = 0});

  final int initLevel;

  final loading = true.obs;
  final error = RxnString();
  final levels = <KnightConfigLevelItem>[].obs;

  /// 底栏文案。load 后写入，页面直接 Obx 读这些字段。
  final peerageTitle = ''.obs;
  final bottomDesc = ''.obs;
  final bottomBtnTitle = ''.obs;

  TabController? tabController;

  int get currentLevel => SessionInfo.currentUser?.knightLevel ?? 0;

  KnightConfigLevelItem? get currentLevelItem {
    for (final item in levels) {
      if (item.level == currentLevel) return item;
    }
    return null;
  }

  bool get hasKnight => currentLevel > 0;

  bool get hasMaxKnight {
    if (levels.isEmpty) return false;
    return currentLevel == levels.last.level;
  }

  String get _bottomCarInfo {
    final cars = SessionInfo.currentUser?.cars.where((e) => !e.expired).toList() ?? const [];
    if (cars.isEmpty) return '';
    var minValue = 1000;
    for (final car in cars) {
      minValue = min(car.carMetaInfo.level.value, minValue);
    }
    final maxCars = cars.where((e) => e.carMetaInfo.level.value == minValue).toList();
    if (maxCars.isEmpty) return '';
    var last = maxCars.first;
    for (final car in maxCars) {
      if (car.expireTime > last.expireTime) last = car;
    }
    var text =
        'Activate the top level car: ${last.carMetaInfo.name} ${last.carMetaInfo.level.name}';
    if (minValue == CarLevel.SSS.value) {
      text = '$text | Number of activated SSS-level cars: ${maxCars.length}';
    }
    return text;
  }

  @override
  void onReady() {
    super.onReady();
    load();
  }

  @override
  void onClose() {
    tabController?.dispose();
    tabController = null;
    super.onClose();
  }

  Future<void> load({bool reset = false}) async {
    if (reset) {
      loading.value = true;
      error.value = null;
      levels.clear();
    }
    loading.value = true;
    error.value = null;
    try {
      await SessionInfo.refreshUserInfo();
      final res = await ChimoApis.knight.configList();
      if (!res.ok || res.data == null) {
        error.value = res.message.trim().isEmpty ? 'Failed to load' : res.message;
        return;
      }
      final list = res.data!.list.toList(growable: false);
      // 先建 TabController，再写 levels，避免 Obx 读到空 controller。
      _rebuildTabs(list);
      levels.assignAll(list);
      _syncBottomBar();
    } catch (e) {
      error.value = '$e';
    } finally {
      loading.value = false;
    }
  }

  void _syncBottomBar() {
    if (!hasKnight) {
      peerageTitle.value = "You haven't unlocked any peerage yet.";
      bottomDesc.value = 'Activate your cars to earn peerage.';
      bottomBtnTitle.value = 'Go Buy';
      return;
    }
    peerageTitle.value = currentLevelItem?.title ?? 'Lv.$currentLevel';
    if (hasMaxKnight) {
      bottomDesc.value = 'Congratulations, noble user!';
      bottomBtnTitle.value = 'Go Renew';
    } else {
      bottomDesc.value = _bottomCarInfo;
      bottomBtnTitle.value = 'Go Upgrade';
    }
  }

  void _rebuildTabs(List<KnightConfigLevelItem> list) {
    tabController?.dispose();
    tabController = null;
    if (list.isEmpty) return;
    var index = 0;
    for (var i = 0; i < list.length; i++) {
      final level = list[i].level;
      if (initLevel > 0) {
        if (level == initLevel) index = i;
      } else if (level == currentLevel) {
        index = i;
      }
    }
    tabController = TabController(initialIndex: index, length: list.length, vsync: this);
  }

  Future<void> onBottomTap() async {
    if (hasMaxKnight) {
      await AppJumper.toMineGarage();
    } else {
      await AppJumper.toMountBlindBox(refer: 'knight');
    }
    await load();
  }

  Future<void> openKnapsack() async {
    await AppJumper.toMountKnapsack();
    await load();
  }
}

import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/car.pb.dart';
import '../../../common/models/server_client/common/car.pb.dart';
import '../../../common/utils/app_log.dart';
import '../../../common/utils/app_toast.dart';

/// 座驾盲盒列表。对齐 joyride `BlindBoxMainPage` 数据层。
class BlindBoxLogic extends GetxController {
  BlindBoxLogic({this.refer = 'garage'});

  /// 来源。对齐 joyride：`garage` / `knight` / …
  final String refer;

  final loading = true.obs;
  final error = RxnString();
  final boxes = <CarBlindBoxGetListRspData_CarBlindBox>[].obs;
  final pageIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    AppLog.i('blind_box_view', body: {'refer': refer});
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      final res = await ChimoApis.car.blindBoxList();
      if (!res.ok || res.data == null) {
        error.value = res.message.trim().isEmpty ? 'Failed to load' : res.message;
        return;
      }
      boxes.assignAll(res.data!.carBlindBoxList);
      if (pageIndex.value >= boxes.length) pageIndex.value = 0;
    } catch (e) {
      error.value = '$e';
    } finally {
      loading.value = false;
    }
  }

  void onPageChanged(int index) {
    pageIndex.value = index;
  }
}

/// 单档盲盒。对齐 joyride `BlindBoxController`（PAG 状态机）。
class BlindBoxTierLogic extends GetxController {
  BlindBoxTierLogic(this.box, {required this.refer});

  final CarBlindBoxGetListRspData_CarBlindBox box;
  final String refer;

  /// 0 待机 / 1 开箱动画 / 2 可激活驾驶。
  final state = 0.obs;
  final opening = false.obs;
  final carInfoText = ''.obs;
  final carImgUrl = ''.obs;
  final openedCard = Rxn<UserCarCard>();

  String get markingText => box.hasAct() ? box.act.markingText : '';

  String get normalPag {
    return switch (box.level) {
      CarBlindBoxLevel.ADVANCE => AppAssets.mountBlindBeforeSs,
      CarBlindBoxLevel.LUXURY => AppAssets.mountBlindBeforeSss,
      _ => AppAssets.mountBlindBeforeS,
    };
  }

  String get openingPag {
    return switch (box.level) {
      CarBlindBoxLevel.ADVANCE => AppAssets.mountBlindAfterSs,
      CarBlindBoxLevel.LUXURY => AppAssets.mountBlindAfterSss,
      _ => AppAssets.mountBlindAfterS,
    };
  }

  Future<void> openBox() async {
    if (state.value != 0 || opening.value) return;

    final price = box.hasAct() ? box.act.actPrice : box.price;
    if (box.couponCount <= 0) {
      final cash = await ChimoApis.cash.balance();
      if (cash.ok && cash.data != null && cash.data!.coin < price) {
        final coin = cash.data!.coin;
        await AppJumper.showRechargeSheet(
          price: price.toInt(),
          diffCoin: (price - coin).toInt(),
        );
        return;
      }
    }

    opening.value = true;
    try {
      final res = await ChimoApis.car.openBlindBox(
        box.id,
        actId: box.hasAct() ? box.act.id : null,
      );
      if (!res.ok || res.data == null || !res.data!.hasCard()) {
        AppLog.i(
          'blind_box_buy',
          body: {'type': box.level.name, 'is_success': false, 'refer': refer},
        );
        AppToast.info(res.message.trim().isEmpty ? 'Open failed' : res.message);
        return;
      }
      final card = res.data!.card;
      AppLog.i(
        'blind_box_buy',
        body: {
          'type': box.level.name,
          'is_success': true,
          'refer': refer,
          'car_id': card.id.toInt(),
        },
      );
      if (box.couponCount > 0) {
        box.couponCount = box.couponCount - 1;
      }
      openedCard.value = card;
      carImgUrl.value = card.carMetaInfo.rightImgLink;
      carInfoText.value =
          '${card.carMetaInfo.level.name} level car [${card.carMetaInfo.name}].';
      state.value = 1;
    } finally {
      opening.value = false;
    }
  }

  void onOpeningEnded() {
    if (state.value == 1) state.value = 2;
  }

  Future<void> activateAndDrive() async {
    final card = openedCard.value;
    if (card == null || opening.value || state.value != 2) return;
    opening.value = true;
    try {
      final activate = await ChimoApis.car.activateCard(card.id);
      if (!activate.ok || activate.data == null) {
        AppToast.info(activate.message.trim().isEmpty ? 'Activate failed' : activate.message);
        return;
      }
      final drive = await ChimoApis.car.drive(activate.data!.userCarId);
      if (!drive.ok) {
        AppToast.info(drive.message.trim().isEmpty ? 'Drive failed' : drive.message);
        return;
      }
      AppToast.info('Drive success');
      await SessionInfo.refreshUserInfo();
      // 对齐 joyride `closeBox()`：留在盲盒页。
      closeBox();
    } finally {
      opening.value = false;
    }
  }

  void closeBox() {
    state.value = 0;
    carImgUrl.value = '';
    carInfoText.value = '';
    openedCard.value = null;
  }
}

import 'package:fixnum/fixnum.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/models/server_client/car.pb.dart';
import '../../../common/models/server_client/common/car.pb.dart';
import '../../../common/utils/app_toast.dart';

/// 我的车库。对齐 joyride `MineCarsModel` → `/car/*`。
class MineCarsLogic extends GetxController {
  final loading = true.obs;
  final acting = false.obs;
  final error = RxnString();
  final cars = <UserCar>[].obs;
  final couponCount = 0.obs;

  final plans = <CarRenewalPlanGetListRspData_RenewalPlan>[].obs;
  final selectedPlan = Rxn<CarRenewalPlanGetListRspData_RenewalPlan>();
  final plansLoading = false.obs;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      final res = await ChimoApis.car.garageList();
      if (!res.ok || res.data == null) {
        error.value = res.message.trim().isEmpty ? 'Failed to load' : res.message;
        return;
      }
      cars.assignAll(res.data!.carList);
      await _loadCoupons();
    } catch (e) {
      error.value = '$e';
    } finally {
      loading.value = false;
    }
  }

  Future<void> _loadCoupons() async {
    final res = await ChimoApis.car.blindBoxList();
    if (!res.ok || res.data == null) return;
    var count = 0;
    for (final box in res.data!.carBlindBoxList) {
      count += box.couponCount.toInt();
    }
    couponCount.value = count;
  }

  Future<void> drive(UserCar car) async {
    if (car.expired || car.driving || acting.value) return;
    acting.value = true;
    try {
      final res = await ChimoApis.car.drive(car.id);
      if (!res.ok) {
        AppToast.info(res.message.trim().isEmpty ? 'Drive failed' : res.message);
        return;
      }
      AppToast.info('Drive success');
      await SessionInfo.refreshUserInfo();
      await load();
    } finally {
      acting.value = false;
    }
  }

  Future<bool> loadRenewalPlans(Int64 carId) async {
    plansLoading.value = true;
    plans.clear();
    selectedPlan.value = null;
    try {
      final res = await ChimoApis.car.renewalPlans(carId);
      if (!res.ok || res.data == null) {
        AppToast.info(res.message.trim().isEmpty ? 'Failed to load plans' : res.message);
        return false;
      }
      final list = res.data!.renewalPlanList.toList(growable: false);
      plans.assignAll(list);
      if (list.isNotEmpty) selectedPlan.value = list.first;
      return list.isNotEmpty;
    } finally {
      plansLoading.value = false;
    }
  }

  void selectPlan(CarRenewalPlanGetListRspData_RenewalPlan plan) {
    selectedPlan.value = plan;
  }

  Future<bool> renew(UserCar car) async {
    final plan = selectedPlan.value;
    if (plan == null || acting.value) return false;

    final need = plan.hasAct() ? plan.act.actPrice : plan.price;
    final cash = await ChimoApis.cash.balance();
    if (cash.ok && cash.data != null && cash.data!.coin < need) {
      final coin = cash.data!.coin;
      // 对齐 joyride：续费金币不足弹充值半屏。
      await AppJumper.showRechargeSheet(
        price: need.toInt(),
        diffCoin: (need - coin).toInt(),
      );
      return false;
    }

    acting.value = true;
    try {
      final res = await ChimoApis.car.renew(
        carId: car.id,
        planId: plan.id,
        actId: plan.hasAct() ? plan.act.id : null,
      );
      if (!res.ok) {
        AppToast.info(res.message.trim().isEmpty ? 'Renew failed' : res.message);
        return false;
      }
      AppToast.info('Battery life renewed');
      await SessionInfo.refreshUserInfo();
      await load();
      return true;
    } finally {
      acting.value = false;
    }
  }
}

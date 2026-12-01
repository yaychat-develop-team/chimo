import 'package:fixnum/fixnum.dart';
import 'package:get/get.dart';

import '../../../app/chimo_api.dart';
import '../../../app/session_info.dart';
import '../../../common/models/server_client/car.pb.dart';
import '../../../common/utils/app_toast.dart';

/// 座驾车卡背包。对齐 joyride `KnapsackModel`。
class KnapsackLogic extends GetxController {
  final loading = true.obs;
  final acting = false.obs;
  final error = RxnString();
  final cards = <CarCardGetListRspData_UserCarCard>[].obs;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      final res = await ChimoApis.car.cardList();
      if (!res.ok || res.data == null) {
        error.value = res.message.trim().isEmpty ? 'Failed to load' : res.message;
        return;
      }
      cards.assignAll(res.data!.carCardList);
    } catch (e) {
      error.value = '$e';
    } finally {
      loading.value = false;
    }
  }

  Future<void> activate(Int64 id) async {
    if (acting.value) return;
    acting.value = true;
    try {
      final res = await ChimoApis.car.activateCard(id);
      if (!res.ok) {
        AppToast.info(res.message.trim().isEmpty ? 'Activate failed' : res.message);
        return;
      }
      // 对齐 joyride：背包「Open now」只激活进车库，开车在车库页操作。
      AppToast.info('Activated');
      await SessionInfo.refreshUserInfo();
      await load();
    } finally {
      acting.value = false;
    }
  }
}

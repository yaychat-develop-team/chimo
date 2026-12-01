import 'package:dio/dio.dart';
import 'package:fixnum/fixnum.dart';

import '../../../common/models/server_client/car.pb.dart';
import '../http/api_result.dart';
import '../http/http.dart';

/// 座驾 / 车库。对齐 joyride `VehicleApi` → `/car/*`。
///
/// 请求体与 joyride 一致：`GeneratedMessage` → JSON `{"bizParam":...}`，
/// 不要默认走 protobuf 二进制（否则服务端会 System error）。
class CarApi {
  const CarApi();

  static final _jsonBody = Options(
    headers: {Headers.contentTypeHeader: Headers.jsonContentType},
  );

  /// 车库列表。
  Future<ApiResult<CarInGarageGetListRspData>> garageList() {
    return Http.ins.postAndParse<CarInGarageGetListRspData>(
      '/car/in-garage/get-list',
      options: _jsonBody,
    );
  }

  /// 座驾盲盒档位。
  Future<ApiResult<CarBlindBoxGetListRspData>> blindBoxList() {
    return Http.ins.postAndParse<CarBlindBoxGetListRspData>(
      '/car/blind-box/get-list',
      options: _jsonBody,
    );
  }

  /// 开启座驾盲盒。
  Future<ApiResult<CarBlindBoxOpenRspData>> openBlindBox(Int64 id, {Int64? actId}) {
    return Http.ins.postAndParse<CarBlindBoxOpenRspData>(
      '/car/blind-box/open',
      data: CarBlindBoxOpenReq(id: id, actId: actId),
      options: _jsonBody,
    );
  }

  /// 驾驶 / 更换当前座驾。
  Future<ApiResult<void>> drive(Int64 id) {
    return Http.ins.postAndParse(
      '/car/drive',
      data: CarDriveReq(id: id),
      options: _jsonBody,
    );
  }

  /// 续期方案列表。
  Future<ApiResult<CarRenewalPlanGetListRspData>> renewalPlans(Int64 carId) {
    return Http.ins.postAndParse<CarRenewalPlanGetListRspData>(
      '/car/renewal-plan/get-list',
      data: CarRenewalPlanGetListReq(id: carId),
      options: _jsonBody,
    );
  }

  /// 座驾续期。
  Future<ApiResult<CarRenewalRspData>> renew({
    required Int64 carId,
    required Int64 planId,
    Int64? actId,
  }) {
    return Http.ins.postAndParse<CarRenewalRspData>(
      '/car/renewal',
      data: CarRenewalReq(carId: carId, planId: planId, actId: actId),
      options: _jsonBody,
    );
  }

  /// 未激活车卡列表。对齐 joyride `KnapsackApi.getKnapsackList`。
  Future<ApiResult<CarCardGetListRspData>> cardList() {
    return Http.ins.postAndParse<CarCardGetListRspData>(
      '/car/card/get-list',
      options: _jsonBody,
    );
  }

  /// 激活车卡。对齐 joyride `KnapsackApi.activeVehicle`。
  Future<ApiResult<CarCardActivateResp>> activateCard(Int64 id) {
    return Http.ins.postAndParse<CarCardActivateResp>(
      '/car/card/activate',
      data: CarCardActivateReq(id: id),
      options: _jsonBody,
    );
  }
}

import 'package:dio/dio.dart';

import '../../../common/models/server_client/knight.pb.dart';
import '../http/api_result.dart';
import '../http/http.dart';

/// 爵位 / Peerage。对齐 joyride `KnightApi`。
class KnightApi {
  const KnightApi();

  static final _jsonBody = Options(
    headers: {Headers.contentTypeHeader: Headers.jsonContentType},
  );

  /// 爵位等级与权益配置。
  Future<ApiResult<KnightConfigResp>> configList() {
    return Http.ins.postAndParse<KnightConfigResp>(
      '/knight/get_config_list',
      options: _jsonBody,
    );
  }
}

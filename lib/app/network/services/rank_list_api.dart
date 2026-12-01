import '../../../common/models/server_client/ranking_list.pb.dart';
import '../http/api_result.dart';
import '../http/http.dart';

/// 排行榜。对齐 joyride `RankListApi`。
class RankListApi {
  const RankListApi();

  Future<ApiResult<GetRankingListResp>> getRankList(
    RankingListType type, {
    int giftId = 0,
  }) {
    return Http.ins.getAndParse<GetRankingListResp>(
      '/ranking-list/rank',
      query: {'type': type.name, 'giftId': '$giftId'},
    );
  }
}

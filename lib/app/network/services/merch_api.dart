import 'package:dio/dio.dart';

import '../../../common/models/server_client/commodity.pb.dart';
import '../../../common/models/server_client/merch/gacha.pb.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../http/api_result.dart';
import '../http/http.dart';

/// 市集 / Gacha。对齐 joyride `MerchApi`。
class MerchApi {
  const MerchApi();

  static final _jsonBody = Options(
    headers: {Headers.contentTypeHeader: Headers.jsonContentType},
  );

  Future<ApiResult<CommodityTabListResp>> getMerchTabs() {
    return Http.ins.getAndParse<CommodityTabListResp>('/merch/tabs');
  }

  Future<ApiResult<MerchListRsp>> getMerchList(String typeName, int pageNum) {
    return Http.ins.getAndParse<MerchListRsp>(
      '/merch/list',
      query: {'type': typeName, 'pageNum': '$pageNum', 'pageSize': '20'},
    );
  }

  Future<ApiResult<void>> addGoodsHot(int gid) {
    return Http.ins.postAndParse('/merch/list/$gid', options: _jsonBody);
  }

  Future<ApiResult<void>> saleMerch(SaleCommodityReq req) {
    return Http.ins.postAndParse('/merch/saleMerch', data: req, options: _jsonBody);
  }

  Future<ApiResult<void>> takeOffMerch(String gid) {
    return Http.ins.postAndParse('/merch/take_off/$gid', options: _jsonBody);
  }

  Future<ApiResult<void>> buyMerch(MerchBuyReq req) {
    return Http.ins.postAndParse('/merch/buy', data: req, options: _jsonBody);
  }

  Future<ApiResult<TradeInfoListRsp>> hotTrade() {
    return Http.ins.getAndParse<TradeInfoListRsp>('/merch/hot/trade');
  }

  Future<ApiResult<UnusedCommodityListRsp>> listUnused() {
    return Http.ins.getAndParse<UnusedCommodityListRsp>('/merch/list/unused');
  }

  Future<ApiResult<TradeInfoListRsp>> buyRecord(int pageNum) {
    return Http.ins.getAndParse<TradeInfoListRsp>(
      '/merch/buy/record',
      query: {'pageNum': '$pageNum', 'pageSize': '20'},
    );
  }

  Future<ApiResult<MerchListRsp>> listings(int pageNum) {
    return Http.ins.getAndParse<MerchListRsp>(
      '/merch/my/listings',
      query: {'pageNum': '$pageNum', 'pageSize': '20'},
    );
  }

  Future<ApiResult<void>> shareMerch(ShareMerchReq req) {
    return Http.ins.postAndParse('/merch/share', data: req, options: _jsonBody);
  }

  Future<ApiResult<RecycleRsp>> preRecycle(RecycleReq req) {
    return Http.ins.postAndParse<RecycleRsp>(
      '/gacha/pre-recycle',
      data: req,
      options: _jsonBody,
    );
  }

  Future<ApiResult<RecycleRsp>> recycle(RecycleReq req) {
    return Http.ins.postAndParse<RecycleRsp>(
      '/gacha/recycle',
      data: req,
      options: _jsonBody,
    );
  }

  Future<ApiResult<void>> publish(PublishWantListingReq req) {
    return Http.ins.postAndParse('/market/want/publish', data: req, options: _jsonBody);
  }

  Future<ApiResult<void>> publishDelete(String pid) {
    return Http.ins.postAndParse('/market/want/delete/$pid', options: _jsonBody);
  }

  Future<ApiResult<WantListingListRsp>> wantList(int pageNum) {
    return Http.ins.getAndParse<WantListingListRsp>(
      '/market/want/list',
      query: {'pageNum': '$pageNum', 'pageSize': '20'},
    );
  }

  Future<ApiResult<WantListingListRsp>> mineWantList(int pageNum) {
    return Http.ins.getAndParse<WantListingListRsp>(
      '/market/want/my',
      query: {'pageNum': '$pageNum', 'pageSize': '20'},
    );
  }

  Future<ApiResult<GachaRecordsRsp>> records(int pageNum) {
    return Http.ins.getAndParse<GachaRecordsRsp>(
      '/gacha/records',
      query: {'pageNum': '$pageNum', 'pageSize': '20'},
    );
  }

  Future<ApiResult<TokenBalanceRsp>> gachaBalance() {
    return Http.ins.getAndParse<TokenBalanceRsp>('/gacha/balance');
  }

  Future<ApiResult<BroadcastEventListRsp>> broadList() {
    return Http.ins.getAndParse<BroadcastEventListRsp>('/merch/broadcast/lists');
  }

  Future<ApiResult<MerchConfigRsp>> merchConfig() {
    return Http.ins.getAndParse<MerchConfigRsp>('/merch/config');
  }
}

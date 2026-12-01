import 'network/services/app_settings_api.dart';
import 'network/services/auction_api.dart';
import 'network/services/auth_api.dart';
import 'network/services/car_api.dart';
import 'network/services/cash_api.dart';
import 'network/services/commodity_api.dart';
import 'network/services/cp_api.dart';
import 'network/services/emote_api.dart';
import 'network/services/gift_wall_api.dart';
import 'network/services/group_api.dart';
import 'network/services/heart_link_api.dart';
import 'network/services/home_api.dart';
import 'network/services/honor_api.dart';
import 'network/services/knight_api.dart';
import 'network/services/merch_api.dart';
import 'network/services/rank_list_api.dart';
import 'network/services/relation_api.dart';
import 'network/services/report_api.dart';
import 'network/services/romance_api.dart';
import 'network/services/room_api.dart';
import 'network/services/upload_api.dart';
import 'network/services/user_api.dart';

export 'network/http/api_result.dart';
export 'network/http/http.dart';
export 'network/services/app_settings_api.dart';
export 'network/services/auction_api.dart';
export 'network/services/auth_api.dart';
export 'network/services/car_api.dart';
export 'network/services/cash_api.dart';
export 'network/services/commodity_api.dart';
export 'network/services/cp_api.dart';
export 'network/services/emote_api.dart';
export 'network/services/gift_wall_api.dart';
export 'network/services/group_api.dart';
export 'network/services/heart_link_api.dart';
export 'network/services/home_api.dart';
export 'network/services/honor_api.dart';
export 'network/services/knight_api.dart';
export 'network/services/merch_api.dart';
export 'network/services/rank_list_api.dart';
export 'network/services/relation_api.dart';
export 'network/services/report_api.dart';
export 'network/services/romance_api.dart';
export 'network/services/room_api.dart';
export 'network/services/upload_api.dart';
export 'network/services/user_api.dart';

/// 各领域类型化 API 服务的静态门面。
///
/// 业务层优先使用 `ChimoApis.user.profile()`（类型化结果）。
abstract final class ChimoApis {
  static const auth = AuthApi();
  static const user = UserApi();
  static const relation = RelationApi();
  static const group = GroupApi();
  static const home = HomeApi();
  static const cash = CashApi();
  static const car = CarApi();
  static const knight = KnightApi();
  static const commodity = CommodityApi();
  static const merch = MerchApi();
  static const rankList = RankListApi();
  static const giftWall = GiftWallApi();
  static const honor = HonorApi();
  static const app = AppSettingsApi();
  static const emote = EmoteApi();
  static const report = ReportApi();
  static const room = RoomApi();
  static const auction = AuctionApi();
  static const cp = CpApi();
  static const heartLink = HeartLinkApi();
  static const romance = RomanceApi();
  static const upload = UploadApi();
}

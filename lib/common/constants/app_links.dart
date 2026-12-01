import '../../app/app_config.dart';

/// 站外固定页面。协议、官网不要在各页面里再写一遍。
abstract final class AppLinks {
  static const String userAgreement = 'https://www.chimoapp.com/agreements/yonghufuwu.html';
  static const String privacyAgreement = 'https://www.chimoapp.com/agreements/yinsi.html';
  static const String accountCancellation = 'https://www.chimoapp.com/agreements/zhanghuzhuxiao.html';
  static const String officialWebsite = 'https://test-h5.chimoapp.com';

  /// 协议 / 说明页根域名。对齐 joyride `UrlConfig.protocolDomain`。
  static const String protocolHost = 'https://www.chimoapp.com/agreements';

  /// H5 活动页根域名。
  ///
  /// 当前测试/正式环境活动页部署在 yaychat H5（与接口、`gsWorkbenchUrl` 同源）；
  /// `*.chimoapp.com` 仅有营销落地页，没有 `IntimacyMission` 等活动路由。
  static String get h5Host =>
      AppConfig.isOfficial ? 'https://h5.yaychat.net' : 'https://test-h5.yaychat.net';

  /// 21 日亲密任务页。对齐 joyride `UrlConfig.intimacyMission`。
  static String intimacyMission(String activityId) =>
      '$h5Host/IntimacyMission?activityId=$activityId&is_full_screen=1';

  /// Lucky Buff 说明。对齐 joyride `LuckyBuff.html?type=`。
  static String luckyBuffHelp({int payCurrency = 0}) =>
      '$protocolHost/LuckyBuff.html?type=$payCurrency';

  /// Lucky 礼物开箱说明。对齐 joyride `LuckyBox.html?type=`。
  static String luckyBoxHelp({int payCurrency = 0}) =>
      '$protocolHost/LuckyBox.html?type=$payCurrency';

  /// 爵位说明。对齐 joyride `Nobility.html`。
  static const String nobilityHelp = '$protocolHost/Nobility.html';

  /// 座驾盲盒规则。对齐 joyride `BlindBoxCaptionL.html`。
  static const String blindBoxHelp = '$protocolHost/BlindBoxCaptionL.html';

  /// 扭蛋 / Stellar H5。对齐 joyride `Gashapon`。
  static String get gashapon => '$h5Host/Gashapon?is_full_screen=1';

  /// 交易规则。对齐 joyride `TradesRules.html`。
  static const String tradeRules = '$protocolHost/TradesRules.html?is_full_screen=1';

  /// EchoHall H5。对齐 joyride `UrlConfig.echoHallUrl`。
  static String get echoHall => '$h5Host/echoHall?is_full_screen=1';
}

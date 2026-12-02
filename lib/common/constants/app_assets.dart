/// 图片路径集中管理。请勿硬编码路径，统一使用这些常量。
///
/// - 包内资源：`assets/images/...`
/// - 同源远程：`app_2_res/assets/images/...`（由 [AppImage] 按前缀转 CDN）
abstract final class AppAssets {
  static const String _common = 'assets/images/common';
  static const String _auth = 'assets/images/auth';
  static const String _home = 'assets/images/home';
  static const String _me = 'assets/images/me';
  static const String _mount = 'app_2_res/assets/images/mount';
  static const String _peerage = 'app_2_res/assets/images/peerage';
  static const String _market = 'app_2_res/assets/images/market';
  static const String _dress = 'assets/images/dress';
  static const String _wallet = 'assets/images/wallet';
  static const String _level = 'app_2_res/assets/images/level';
  static const String _profile = 'assets/images/profile';
  static const String _chat = 'assets/images/chat';
  static const String _msg = 'assets/images/msg';
  static const String _tab = 'assets/images/tab';
  static const String _honor = 'assets/images/honor';

  // ---------- 品牌 / 共用 ----------
  static const String logo = '$_common/logo.webp';
  static const String iconLogo = '$_common/logo_title.webp';
  static const String titleLogo = '$_common/title_logo.webp';
  static const String brandIcon = logo;

  /// 用户头像为空或加载失败时的占位，对齐 Oumi `contact_avatar_default`。
  static const String avatarPlace = '$_common/avatar_default.webp';
  static const String emptyAvatar = avatarPlace;
  static const String defaultAvatar = avatarPlace;

  // ---------- 关系墙（对齐 joyride `common/relation` + 关系改版） ----------
  static const String _relation = '$_common/relation';
  static const String relationHolder = '$_relation/holder.webp';
  static const String relationBelovedBg = 'app_2_res/assets/images/common/relation/beloved_bg.webp';
  static const String relationEmptyAvatar = 'app_2_res/assets/images/common/relation/empty_avatar.webp';
  static const String relationHidden = 'app_2_res/assets/images/common/relation/hidden.svg';
  static const String relationVisible = 'app_2_res/assets/images/common/relation/visible.svg';
  static const String relationLinkStart = 'app_2_res/assets/images/common/relation/link_start.png';
  static const String relationLinkEnd = 'app_2_res/assets/images/common/relation/link_end.png';
  static const String relationWoodNest = 'app_2_res/assets/images/common/relation/wood_nest_inactive.webp';

  static String relationIcon(int type) => 'app_2_res/assets/images/common/relation/icon_$type.webp';
  static String relationBgSmall(int type) => '$_relation/bg_small_$type.webp';
  static String relationBgBig(int type) => '$_relation/bg_big_$type.webp';
  static const String cameraIcon = '$_chat/input_img.webp';
  static const String backArrow = '$_common/back_arrow.svg';
  static const String closeCircle = '$_common/lock.svg';
  static const String lockIcon = '$_common/lock.svg';
  static const String halfRightArrow = 'app_2_res/assets/images/common/half_right_arrow.svg';
  static const String triangleUp = '$_common/triangle_up.svg';
  static const String triangleDown = '$_common/triangle_down.svg';
  static const String triangleRight = '$_common/triangle_right.svg';
  static const String telegramIcon = 'app_2_res/assets/images/common/telegram_icon.webp';
  static const String roundPlayIcon = 'app_2_res/assets/images/common/ic_round_play.svg';

  // 录音
  static const String recordBg = '$_profile/bottom_bg.webp';

  /// 录音按钮：空闲 / 录音中麦克风。
  static const String audioRecordIcon = '$_profile/yuyin.png';

  /// 录音按钮：预览播放波形。
  static const String audioPlayingIcon = '$_profile/Group 145.png';

  /// 录音预览：重试 / 确认。
  static const String audioRefreshIcon = '$_profile/retry.webp';
  static const String audioFinishIcon = '$_profile/Affirm.png';
  static const String audioPlayIcon = audioPlayingIcon;
  static const String audioWaveLine = '$_profile/Vector 272.png';
  static const String audioWaveAnim = '$_profile/Group 145.png';

  /// 资料页 / Voice Note / 神秘卡：静态音浪。
  static const String voiceWaveLine = '$_profile/voice_wave.webp';

  /// 资料页语音条：播放中的动态波形（原始 webp）。
  static const String voiceWaveAnim = 'app_2_res/assets/images/profile/anim_line_voice.webp';
  static const String voicePlayIcon = 'app_2_res/assets/images/profile/ic_play.svg';
  static const String voicePauseIcon = 'app_2_res/assets/images/profile/ic_pause.svg';
  static const String voiceDeleteIcon = '$_common/delete_icon.webp';

  /// 资料页 Reveal Card 入口左侧插画。对齐 joyride `reveal_card_item.webp`。
  static const String revealCardItem = 'app_2_res/assets/images/profile/reveal_card_item.webp';

  /// 启动页：角色 Logo / 白色 Chimo 标题 / 底部 Slogan。
  static const String splashLogo = logo;
  static const String splashTitle = '$_common/title_logo.webp';
  static const String splashSlogan = '$_auth/launch_title.webp';

  /// 注册后欢迎页：绿色 Chimo 字标。
  static const String brandTitleLogo = iconLogo;

  /// 启动页 / 登录背景与登录按钮图标。
  static const String launchBg = '$_auth/launch_bg.webp';
  static const String loginBg = '$_auth/login_bg.webp';
  static const String appleIcon = '$_auth/apple_icon.webp';
  static const String emailIcon = '$_auth/email_icon.webp';
  static const String agreeChecked = '$_auth/item_select.webp';
  static const String agreeUnchecked = '$_auth/item_unselect.webp';
  static const String agreeCheckedBlack = '$_auth/item_select_black.webp';
  static const String agreeUncheckedBlack = '$_auth/item_unselect_black.webp';

  // ---------- 首页 ----------
  /// 首页顶栏光晕背景。
  static const String homeTopBg = '$_home/home_top_img.webp';

  /// 首页 Chimo 标题 Logo（约 91×28）。
  static const String homeTitle = '$_home/home_title.webp';

  /// 首页搜索按钮（圆角底，36×36）。
  static const String homeSearchBtn = '$_home/home_search.webp';

  /// 首页群组卡片背景（Popular Groups 等）。
  static const String homeRoomBg = '$_home/home_room_bg.webp';

  /// 「我的群组」横向卡片背景。
  static const String homeMyGroupBg = '$_home/home_item_bg.webp';

  /// 群组成员数图标。
  static const String homePerson = '$_home/home_person.webp';

  /// 群组照片/帖子数图标。
  static const String homeImg = '$_home/home_img.webp';

  /// 首页群组列表：未加入（绿色 +）/ 已加入（灰色勾）。
  static const String homeJoin = '$_home/home_plus.webp';
  static const String homeJoined = '$_home/home_select.webp';

  /// 未加入群组：Photos 锁定空态插图。
  static const String groupUnjoinedLock = '$_home/unjoin.webp';

  /// 会话列表：群组名旁的标签。
  static const String chatGroupTag = '$_home/group_tag.webp';

  /// 群组贵族等级徽章（V1–V6）。
  static String groupLevel(int level) {
    final clamped = level.clamp(1, 6);
    return '$_home/group_level_$clamped.webp';
  }

  static const String homeSearch = homeSearchBtn;
  static const String homeHot = homeJoined;

  /// 首页 Banner 轮播（设计稿 343×100）。
  static const List<String> homeBanners = [homeRoomBg, launchBg];

  /// 部落 / 群组条目背景。
  static const String tribesItemBg = '$_home/tribes_item_bg.webp';

  // ---------- 我的 ----------
  static const String mineBg = '$_me/mine_bg.webp';

  /// 气泡角色顶部背景（已去掉深色填充；弧线在代码中绘制）。
  static const String mineBgTop = '$_me/mine_bg_top.webp';

  /// 钱包 / 等级完整卡片（背景 + 3D 图标）。
  static const String mineWalletCard = '$_me/mine_wallet.webp';
  static const String mineLevelCard = '$_me/mine_level.webp';

  /// 仅钱包 / 等级图标（无卡片底）。
  static const String mineWalletIcon = '$_me/mine_wallet_icon.webp';
  static const String mineLevelIconAsset = '$_me/mine_level_icon.webp';

  /// 金币图标 / 钱包页背景。
  static const String coin = '$_wallet/coin.webp';
  static const String walletBg = '$_wallet/wallet_bg.webp';
  static const String walletTopBg = '$_wallet/wallet_top_bg.webp';

  static const String mineWalletBg = mineWalletCard;
  static const String mineWalletCoin = coin;
  static const String mineBalance = coin;
  static const String mineLevelIcon = mineLevelIconAsset;
  static const String mineItemBg = homeMyGroupBg;
  static const String mineCopy = '$_me/copy.svg';
  static const String mineArrow = '$_common/arrow_right.svg';
  static const String mineInfo = '$_me/mine_info.webp';
  static const String mineBind = '$_me/mine_bind.webp';
  static const String mineHelp = '$_me/mine_help.webp';
  static const String mineSetting = '$_me/mine_setting.webp';
  static const String mineAbout = '$_me/mine_about.webp';
  static const String mineHonor = '$_honor/mine_honor.webp';

  /// 荣誉页顶部光晕背景。
  static const String honorHomeBg = '$_honor/honor_home_bg.webp';

  /// 资料卡 Earned 月桂底图。
  static const String honorEarnedBg = '$_honor/honor_earned_bg.webp';

  /// 荣誉页顶部资料卡背景。
  static const String honorHeaderCardBg = '$_honor/honor_header_card_bg.webp';

  /// 荣誉详情弹窗 / 卡片备用背景（聚光灯光效）。
  static const String honorDetailBg = '$_honor/honor_detail_bg.webp';

  /// 「关于我们」页 Logo。
  static const String aboutLogo = '$_me/about_logo.webp';

  /// 个人页顶栏：菜单、编辑。
  static const String mineMenu = '$_me/mine_menu.webp';
  static const String mineEdit = '$_me/mine_edit.webp';

  /// 设置抽屉入口（后续接入）。
  static const String mineDrawerHelp = '$_me/mine_drawer_help.webp';
  static const String mineDrawerInfo = '$_me/mine_drawer_info.webp';
  static const String mineDrawerFeedback = '$_me/mine_drawer_feedback.webp';
  static const String mineDrawerWorkbench = '$_me/mine_drawer_workbench.webp';
  static const String mineDrawerMagic = '$_me/mine_drawer_magic.webp';
  static const String mineDrawerVerify = '$_me/mine_drawer_verify.webp';

  /// 新个人页入口图标 / 卡片（后续接入）。
  static const String mineEchoHall = '$_me/mine_echo_hall.webp';

  // ---------- EchoHall ----------
  static const String _echoHall = 'assets/images/echo_hall';

  /// EchoHall 头部卡片背景。
  static const String echoHallHeaderCard = '$_echoHall/hall_header_card.webp';
  static const String mineFrame = '$_me/mine_frame.webp';

  /// My Frame 装扮页顶部背景。
  static const String dressBg = '$_me/dress_bg.webp';

  /// 装扮页背景 / 选中态卡片底 / 星级。
  static const String dressFrameBg = '$_dress/frame_bg.webp';
  static const String dressFrameSelectedBg = '$_dress/frame_selected_bg.webp';
  static const String dressStar = '$_dress/star.webp';
  static const String mineMarket = '$_me/mine_market.webp';
  static const String mineCardWallet = '$_me/mine_card_wallet.webp';
  static const String mineGoldCouple = '$_me/mine_gold_couple.webp';
  static const String mineCharmLv = '$_me/mine_charm_lv.webp';
  static const String mineMount = '$_me/mine_mount.webp';

  /// 车库页。对齐 joyride `oumi/mine/car_*`。
  static const String mountPageBg = '$_mount/car_page.webp';
  static const String mountCardBg = '$_mount/car_bg.webp';
  static const String mountBtnDrive = '$_mount/car_btn_left.webp';
  static const String mountBtnRenew = '$_mount/car_btn_right.webp';
  static const String mountBanner = '$_mount/ic_car_banner.webp';
  static const String mountBlindCouponBg = '$_mount/blind_box_coupon_bg.webp';
  static const String mountLevelA = '$_mount/car_a.webp';
  static const String mountLevelB = '$_mount/car_b.webp';
  static const String mountLevelS = '$_mount/car_s.webp';
  static const String mountLevelSs = '$_mount/car_ss.webp';
  static const String mountLevelSss = '$_mount/car_sss.webp';

  /// 座驾盲盒 PAG。对齐 joyride `assets/images/video/blind_*.pag`。
  static const String mountBlindBeforeS = '$_mount/video/blind_before_s.pag';
  static const String mountBlindBeforeSs = '$_mount/video/blind_before_ss.pag';
  static const String mountBlindBeforeSss = '$_mount/video/blind_before_sss.pag';
  static const String mountBlindAfterS = '$_mount/video/blind_after_s.pag';
  static const String mountBlindAfterSs = '$_mount/video/blind_after_ss.pag';
  static const String mountBlindAfterSss = '$_mount/video/blind_after_sss.pag';

  static const String mineMedal = '$_me/mine_medal.webp';
  static const String mineCardPeerage = '$_me/mine_card_peerage.webp';

  /// 爵位页装饰图。对齐 joyride `knight_*.webp` / `circle_close`。
  static const String peerageBg = '$_peerage/knight_bg.webp';
  static const String peerageLight = '$_peerage/knight_light_img.webp';
  static const String peerageTitle = '$_peerage/knight_title_img.webp';
  static const String peerageDefaultImg = '$_peerage/knight_default_img.webp';
  static const String peerageClose = '$_peerage/circle_close.png';

  /// 市集。对齐 joyride `common/market/*`。
  static const String marketTopBg = '$_market/top_bg.webp';
  static const String marketItemBg = '$_market/item_bg.webp';
  static const String marketSold = '$_market/sold.webp';
  static const String marketStellarIcon = '$_market/stellar_icon.webp';
  static const String marketBountyIcon = '$_market/bounty_icon.webp';
  static const String marketForgeIcon = '$_market/forge_icon.webp';
  static const String marketBoardIcon = '$_market/board_icon.webp';
  static const String marketBtn = '$_market/btn.webp';
  static const String marketClose = '$_market/close.webp';
  static const String marketShare = '$_market/share.webp';
  static const String marketPlus = '$_market/plus.webp';
  static const String marketReduce = '$_market/reduce.webp';
  static const String marketAlertTopBg = '$_market/alert_top_bg.webp';
  static const String marketGoodsBg = '$_market/goods_bg.webp';
  static const String marketGoodsItemBg = '$_market/goods_item_bg.webp';
  static const String marketGoodsSold = '$_market/goods_sold.webp';
  static const String marketGoodsSmallBg = '$_market/goods_small_bg.webp';
  static const String marketGoodsSmallBgSelect = '$_market/goods_small_bg_select.webp';
  static const String marketRecycleEmpty = '$_market/recycle_empty.webp';
  static const String marketRecycleIcon = '$_market/recycle_icon.webp';
  static const String marketRecycleItemBg = '$_market/recycle_item_bg.webp';
  static const String marketRankBg = '$_market/rank_bg.webp';
  static const String marketRankHotItemBg = '$_market/rank_hot_item_bg.webp';
  static const String marketRankStartItemBg = '$_market/rank_start_item_bg.webp';
  static const String marketFrame1 = '$_market/frame_1.webp';
  static const String marketFrame2 = '$_market/frame_2.webp';
  static const String marketFrame3 = '$_market/frame_3.webp';
  static const String marketFrameBg1 = '$_market/frame_bg_1.webp';
  static const String marketFrameBg2 = '$_market/frame_bg_2.webp';
  static const String marketFrameBg3 = '$_market/frame_bg_3.webp';

  static const String mineInviteEarn = '$_me/mine_invite_earn.webp';
  static const String minePet = '$_me/mine_pet.webp';
  static const String mineCardWealth = '$_me/mine_card_wealth.webp';

  /// 个人资料页顶部背景。
  static const String personalBg = '$_profile/personal_bg.webp';
  static const String infoBg = '$_profile/info_bg.webp';
  static const String protocolBg = '$_profile/protocol_bg.webp';

  /// 等级页（forya MineLevelPage 远程资源）。
  static const String levelBg = '$_level/level_page_bg.webp';
  static const String levelPrivilegeAccent = '$_level/level_page_tag.webp';
  static const String levelPrivilegeBadge = '$_level/level_page_icon_1.webp';
  static const String levelPrivilegeAssist = '$_level/level_page_icon_2.webp';

  /// 按 forya `levelIndex` 取卡片 / 主徽章（0–5 → 文件 1–6）。
  static String levelCardBg(int levelIndex) =>
      '$_level/level_bg_${levelIndex.clamp(0, 5) + 1}.webp';
  static String levelBadgeHero(int levelIndex) =>
      '$_level/level_bg_icon_${levelIndex.clamp(0, 5) + 1}.webp';

  // ---------- 消息 / 聊天 ----------
  /// 消息列表顶部光晕背景。
  static const String msgBg = '$_msg/msg_bg.webp';
  static const String msgEmpty = '$_chat/empty_no_msg.webp';
  static const String msgContacts = '$_chat/chats_contacts.svg';
  static const String msgSearch = '$_chat/chats_search.svg';

  /// 好友 / 关注空态插图。
  static const String friendsEmpty = '$_common/empty_no_data.webp';
  static const String emptyNoSearch = '$_common/empty_no_search.webp';
  static const String emptyNoWifi = '$_common/empty_no_wifi.webp';

  /// 会话 / 群组导航栏「更多」（⋯）。
  static const String msgMore = '$_chat/chat_dm_more.svg';

  /// 性别徽章图标。
  static const String genderMan = '$_profile/man.webp';
  static const String genderWoman = '$_profile/woman.webp';

  /// 礼物墙（对齐 oumi `res0/gift_wall`）。
  static const String _giftWall = 'app_2_res/assets/images/profile/gift_wall';
  static const String giftWallBg = '$_giftWall/gift_wall_bg.webp';
  static const String giftWallEmpty = '$_giftWall/gift_wall_empty.webp';
  static const String giftWallTabGifts = '$_giftWall/tab_gift_wall.webp';
  static const String giftWallTabCards = '$_giftWall/tab_cards.webp';
  static const String giftWallLevelNumBg = '$_giftWall/level_num_bg.webp';
  static const String giftWallItemBgGray = '$_giftWall/gift_item_bg_gray.webp';
  static const String giftWallAdd = '$_giftWall/add.webp';
  static const String giftWallReduce = '$_giftWall/reduce.webp';
  static const String giftWallCardItemBg = '$_giftWall/card_item_bg.webp';
  static const String giftWallCardDetailBg = '$_giftWall/card_detail_bg.webp';
  static const String giftWallCardDetailBorder = '$_giftWall/card_detail_border.webp';
  static const String giftWallCardTipsBg = '$_giftWall/card_tips_bg.webp';
  static const String giftWallCardBigBg = '$_giftWall/card_big_bg.webp';
  static const String giftWallCardSuccessBg = '$_giftWall/card_success_bg.webp';
  static const String giftWallCardSuccessTips = '$_giftWall/card_success_tips.webp';
  static String giftWallLevelBg(int level) => '$_giftWall/gift_level_bg_$level.webp';
  static String giftWallItemBg(int level) => '$_giftWall/gift_item_bg_$level.webp';
  static String giftWallCardLevelTag(int level) => '$_giftWall/card_level_tag_$level.webp';

  /// 聊天资料卡标签（身高 / 体重）。
  static const String tagHeight = 'app_2_res/assets/images/profile/ic_height.svg';
  static const String tagWeight = 'app_2_res/assets/images/profile/ic_weight.svg';
  /// Reveal Card About：星座图标。对齐 oumi `start_info_icon.webp`。
  static const String tagZodiac = 'app_2_res/assets/images/profile/start_info_icon.webp';

  /// 资料设置：性别卡片（未选 / 已选）。
  static const String genderMaleImg = '$_profile/man_img.webp';
  static const String genderFemaleImg = '$_profile/woman_img.webp';
  static const String genderMaleSelected = '$_profile/man_select.webp';
  static const String genderFemaleSelected = '$_profile/woman_select.webp';

  /// 旧版全幅推广图（保留作回退）。
  static const String msgPromo = '$_home/home_tips.webp';
  static const String msgPromoAlt = launchBg;

  /// 会话页推广 Banner 插图（Figma 39:428）。
  static const String msgPromoHand = '$_chat/chats_promo_hand.png';
  static const String msgPromoHi = '$_chat/chats_promo_hi.png';
  static const String msgPromoClose = '$_chat/chats_promo_close.svg';

  /// 会话标题下的曲线装饰。
  static const String chatTitleTips = '$_chat/chats_title_underline.svg';

  /// 标题旁的官方认证勾。
  static const String chatVerified = '$_chat/chats_verified.svg';

  /// 标题旁的 Soulmate 手写徽章。
  static const String chatSoulmate = '$_chat/chats_soulmate.svg';

  /// 会话列表左滑「置顶」/「取消置顶」/「删除」（36 圆形资源）。
  static const String msgPin = '$_chat/chats_swipe_pin.svg';
  static const String msgUnpin = '$_chat/unpin.webp';
  static const String msgSwipeDelete = '$_chat/chats_swipe_delete.svg';

  /// 通用删除图标（位图；用于左滑操作以外的场景）。
  static const String msgDelete = '$_common/delete_icon.webp';

  /// 聊天详情 / 全局返回图标。
  static const String chatBack = 'app_2_res/assets/images/chat/half_back.svg';

  /// 私聊详情返回（Figma 55:274）。
  static const String chatDmBack = '$_chat/chat_dm_back.svg';

  /// 导航栏私聊更多（⋯）。
  static const String chatDmMore = '$_chat/chat_dm_more.svg';

  /// 聊天输入栏：语音 / 图片 / 表情 / 礼物 / Wish（私聊 Figma）。
  static const String inputVoice = '$_chat/input_voice.webp';
  static const String inputImage = '$_chat/input_img.webp';

  /// 旧版表情（群聊 / 非私聊）；私聊使用 [chatDmEmoji]。
  static const String inputEmoji = '$_chat/input_emoji.webp';
  static const String chatDmEmoji = '$_chat/chat_dm_emoji.svg';
  static const String chatVoice = '$_chat/chat_dm_tool_voice.svg';
  static const String chatImg = '$_chat/chat_dm_tool_img.svg';
  static const String chatGift = '$_chat/chat_dm_tool_gift.png';
  static const String chatWish = '$_chat/chat_dm_tool_wish.svg';

  /// 资料页礼物按钮（优先使用专用资源）。
  static const String giftIcon = '$_chat/chat_gift.webp';

  /// 举报 / 系统消息图标。
  static const String reportIcon = '$_chat/report_icon.webp';
  static const String sysIcon = '$_chat/sys_icon.webp';

  /// 用户资料底部弹层背景（右上绿光）。
  static const String userSheetCover = '$_profile/user_sheet_cover.webp';

  // ---------- 底部 Tab（Home、Hot、Chat、Me）----------
  static const String tabHome = '$_tab/tab_home.webp';
  static const String tabHomeSelected = '$_tab/tab_home_select.webp';
  static const String tabHot = '$_tab/tab_hot.webp';
  static const String tabHotSelected = '$_tab/tab_hot_select.webp';
  static const String tabChats = '$_tab/tab_msg.webp';
  static const String tabChatsSelected = '$_tab/tab_msg_select.webp';
  static const String tabMe = '$_tab/tab_mine.webp';
  static const String tabMeSelected = '$_tab/tab_mine_select.webp';

  /// 资源是否为 SVG。
  static bool isSvg(String asset) => asset.toLowerCase().endsWith('.svg');

  // ---------- 语音房底部栏 ----------
  static const String _room = 'assets/images/room/common';

  /// 输入框内表情。
  static const String roomEmojiMenu = '$_room/emoji_menu.webp';

  /// 礼物。对齐 oumi `oumi/room/room_gift.webp`。
  static const String roomGiftMenu = 'app_2_res/assets/images/room/common/room_gift.webp';

  /// 房间消息铃铛。
  static const String roomMsgMenu = '$_room/msg_menu.webp';

  /// 更多功能。
  static const String roomFuncMenu = '$_room/func_menu.webp';

  /// 更多房间箭头。
  static const String roomArrowRight = '$_room/icon_arrow_right.webp';

  /// 房间公告。
  static const String roomBulletin = '$_room/icon_bulletin.webp';

  /// 房间热度。
  static const String roomFire = '$_room/icon_fire.webp';

  /// 房间游戏入口。
  static const String roomGames = '$_room/icon_games.webp';

  /// 座驾入场横条背景（按等级）。对齐 joyride `oumi/room/join_bg_*.webp`。
  static const String roomJoinBgB = 'app_2_res/assets/images/room/common/join_bg_b.webp';
  static const String roomJoinBgA = 'app_2_res/assets/images/room/common/join_bg_a.webp';
  static const String roomJoinBgS = 'app_2_res/assets/images/room/common/join_bg_s.webp';
  static const String roomJoinBgSs = 'app_2_res/assets/images/room/common/join_bg_ss.webp';
  static const String roomJoinBgSss = 'app_2_res/assets/images/room/common/join_bg_sss.webp';

  static String roomJoinBg(String level) {
    switch (level) {
      case 'SSS':
        return roomJoinBgSss;
      case 'SS':
        return roomJoinBgSs;
      case 'S':
        return roomJoinBgS;
      case 'A':
        return roomJoinBgA;
      default:
        return roomJoinBgB;
    }
  }

  /// 公屏性别标：男。
  static const String roomMale = '$_room/icon_male.webp';

  /// 公屏性别标：女。
  static const String roomFemale = '$_room/icon_female.webp';

  /// giftRank 前三名头像王冠（着色区分名次）。
  static const String roomKing = '$_room/icon_king.webp';

  /// 排行榜头像框：第 1 名。
  static const String roomRankNo1 = '$_room/rank_no1.webp';

  /// 排行榜头像框：第 2 名。
  static const String roomRankNo2 = '$_room/rank_no2.webp';

  /// 排行榜头像框：第 3 名。
  static const String roomRankNo3 = '$_room/rank_no3.webp';

  /// 排行榜头像框（1/2/3），越界返回空。
  static String roomRankNo(int rank) {
    switch (rank) {
      case 1:
        return roomRankNo1;
      case 2:
        return roomRankNo2;
      case 3:
        return roomRankNo3;
      default:
        return '';
    }
  }

  /// 排行榜前三卡片底：第 1 名。
  static const String roomRank1CardBg = '$_room/rank1_card_bg.webp';

  /// 排行榜前三卡片底：第 2 名。
  static const String roomRank2CardBg = '$_room/rank2_card_bg.webp';

  /// 排行榜前三卡片底：第 3 名。
  static const String roomRank3CardBg = '$_room/rank3_card_bg.webp';

  /// 排行榜前三卡片底（1/2/3），越界返回空。
  static String roomRankCardBg(int rank) {
    switch (rank) {
      case 1:
        return roomRank1CardBg;
      case 2:
        return roomRank2CardBg;
      case 3:
        return roomRank3CardBg;
      default:
        return '';
    }
  }

  /// 排行榜背景：送礼榜（Top Giver）。
  static const String roomTopGiverBg = '$_room/top_giver_bg.webp';

  /// 排行榜背景：收礼榜（Top Receiver）。
  static const String roomTopReceiverBg = '$_room/top_receiver_bg.webp';

  /// 麦位贡献。
  static const String roomLove = '$_room/icon_love.webp';

  /// 底栏开麦。
  static const String roomMicOn = '$_room/icon_mic_on.webp';

  /// 麦位闭麦。
  static const String roomMicOff = '$_room/icon_mic_off.webp';

  /// 指定麦位自动上麦后的开麦气泡底图。对齐 joyride `mic_on_tips_icon.webp`。
  static const String roomMicOnTipsIcon = 'app_2_res/assets/images/room/common/mic_on_tips_icon.webp';

  /// 缩小房间。
  static const String roomScale = '$_room/icon_scale.webp';

  /// 老板空位。
  static const String roomSeatBoss = '$_room/seat_boss.webp';

  /// 普通空位。
  static const String roomSeatEmpty = '$_room/seat_empty.webp';

  static const String _ht = 'app_2_res/assets/images/room/heart_link';
  static const String htBannerBottom = '$_ht/banner_bottom.webp';
  static const String htBannerTop = '$_ht/banner_top.webp';
  static const String htBannerLine = '$_ht/banner_line.webp';
  static const String htHostBadge = '$_ht/ht_host.webp';
  /// Boss 麦倒计时图标。对齐 joyride `res0/clock.svg`。
  static const String htClock = '$_ht/clock.svg';
  static const String htBtnBg = '$_ht/ht_btn_bg.webp';
  static const String htGiftIcon = '$_ht/gift_icon.webp';
  static const String htTopicBg = '$_ht/topic_bg.webp';
  static const String htTopicBtnBg = '$_ht/topic_btn_bg.webp';
  static const String htTopicCorner = '$_ht/topic_corner.webp';
  static const String htTopicExpand = '$_ht/topic_expand.webp';
  static const String htFoldIcon = '$_ht/fold_icon.webp';
  static const String htRefresh = 'assets/images/room/heart_link/refresh.webp';
  static const String htNoticeIcon = '$_ht/notice_icon.webp';
  static const String htTwoHeart = '$_ht/two_heart_icon.webp';
  static const String htClickTips = '$_ht/click_tips.webp';
  static const String htSecretUnlock = '$_ht/secret_unlock_img.webp';
  static const String htSendGiftBg = '$_ht/send_gift_bg.webp';
  /// 抱麦开麦提示配图。对齐 oumi `res0/mic_on_tips_img.webp`。
  static const String htMicOnTipsImg = '$_ht/mic_on_tips_img.webp';
  /// 礼物面板 Heartie 礼物悬浮提示底图。对齐 oumi `res0/ht_gift_tips_bg.webp`。
  static const String htGiftTipsBg = '$_ht/ht_gift_tips_bg.webp';

  /// Lucky 礼物顶部 buff 区 / 底部 tip。对齐 joyride `lucky_buff/*`、`box_open_bg`。
  static const String _luckyBuff = 'app_2_res/assets/images/room/lucky_buff';
  static const String luckyBuffBg = '$_luckyBuff/bg.png';
  static const String luckyBuffLuckyBg = '$_luckyBuff/lucky_bg.png';
  static const String luckyBuffTitle = '$_luckyBuff/lucky_buff.png';
  static const String luckyBuffBorder = '$_luckyBuff/border.png';
  static const String luckyBuffLuckyBorder = '$_luckyBuff/lucky_border.png';
  static const String luckyBuffAdd = '$_luckyBuff/add.svg';
  static const String luckyBuffCoin = '$_luckyBuff/coin.png';
  static const String luckyBuffSj = '$_luckyBuff/sj.svg';
  static const String luckyBuffHelp = '$_luckyBuff/quesition.png';
  static const String luckyBoxTipsBg = 'assets/images/room/lucky_buff/box_open_bg.png';
  static const String luckyTipsFlashLeft = 'assets/images/room/lucky_buff/flash_left.png';
  static const String luckyTipsFlashRight = 'assets/images/room/lucky_buff/flash_right.png';
  /// 邀请弹窗 / 私聊卡片背景。对齐 oumi `res0/ht_info_bg.webp`。
  static const String htInfoBg = '$_ht/ht_info_bg.webp';
  static const String htTextArrowBg = '$_ht/ht_text_arrow_bg.webp';
  static const String htHouseIcon = '$_ht/house_icon.webp';
  static const String htInfoHeart = '$_ht/ht_info_heart.webp';
  static const String htSecretAvatar = '$_ht/secret_avatar.webp';

  /// 神秘卡弹窗：价格气泡 / CTA 箭头 / 语音 CD。对齐 joyride `SecretCardDialog`。
  static const String htPriceTipsBg = '$_ht/price_tips_bg.webp';
  static const String htArrowRightCircle = '$_ht/arrow_right_circle.webp';
  static const String htCdBg = '$_ht/cd_bg.webp';
  static const String htCdPlay = '$_ht/cd_play.webp';
  static const String htCdPause = '$_ht/cd_pause.webp';
  static const String htPlayIcon = '$_ht/play_icon.svg';

  /// 神秘卡详情语音条波形（播放 / 暂停）。对齐 joyride `voice_*_black_long.webp`。
  static const String htVoicePlayBlackLong = '$_ht/voice_play_black_long.webp';
  static const String htVoicePauseBlackLong = '$_ht/voice_pause_black_long.webp';

  /// Host Control Tab 底部指示（对齐 oumi `home_page_tab_indicator`）。
  static const String htTabIndicator = 'assets/images/room/heart_link/tab_indicator.png';

  /// 最小化浮窗上的音浪。
  static const String roomFloatWave = 'app_2_res/assets/images/room/common/anim_in_room.webp';

  /// 最小化浮窗关闭。
  static const String roomFloatClose = 'app_2_res/assets/images/room/common/icon_float_close.webp';

  /// 麦上剩余时长提示图标。
  static const String roomMicRemain = 'app_2_res/assets/images/room/common/mic_remain_icon.webp';

  /// 「Insufficient On-mic Time」弹窗配图。
  static const String roomMicRemainDialog = 'app_2_res/assets/images/room/common/mic_remain_dialog.webp';

  /// 麦上时长弹窗主图（麦克风 + 闹钟）。
  static const String roomOnMicClock = '$_room/on_mic_clock.webp';

  /// 麦上时长弹窗背景。
  static const String roomOnMicDialogBg = '$_room/on_mic_dialog_bg.webp';

  /// 送礼面板选中人勾选标。
  static const String roomGiftSelected = '$_room/icon_selected.webp';

  /// 冠名公屏条背景。
  static const String roomNamedBg = 'app_2_res/assets/images/room/common/named_room_msg_bg.webp';

  /// 冠名公屏条王冠。
  static const String roomNamedCrown = 'app_2_res/assets/images/room/common/king_hat.webp';

  // ---------- 房间工具 / 用户更多（对齐 oumi `assets/images/oumi/room/tool/*`） ----------
  static const String _roomTool = 'app_2_res/assets/images/room/tool';

  /// 房间工具：分享。对齐 oumi `share.webp`。
  static const String roomToolShare = '$_roomTool/share.webp';

  /// 房间工具：举报。对齐 oumi `report.webp`。
  static const String roomToolReport = '$_roomTool/report.webp';

  /// 房间工具：收藏（未收藏）。对齐 oumi `save.webp`。
  static const String roomToolSave = '$_roomTool/save.webp';

  /// 房间工具：已收藏。对齐 oumi `saved.webp`。
  static const String roomToolSaved = '$_roomTool/saved.webp';

  /// 全员警告（超管）。对齐 joyride `warn.webp`。
  static const String roomToolWarn = '$_roomTool/warn.webp';

  /// 关闭房间。
  static const String roomToolClose = '$_roomTool/close.webp';

  /// 房间设置。
  static const String roomToolSetting = '$_roomTool/setting.webp';

  /// 打开公屏。
  static const String roomToolScreenOpen = '$_roomTool/screen_open.webp';

  /// 关闭公屏。
  static const String roomToolScreenClose = '$_roomTool/screen_close.webp';

  /// 礼物统计开关。
  static const String roomToolStatistic = '$_roomTool/statistic.webp';

  /// 房间倒计时（CP 主持）。
  static const String roomToolTimer = '$_roomTool/timer.webp';

  /// 开启转盘。
  static const String roomToolTurntableOn = '$_roomTool/turntable_on.webp';

  /// 关闭转盘。
  static const String roomToolTurntableOff = '$_roomTool/turntable_off.webp';

  static const String roomToolMusic = '$_roomTool/music.webp';
  static const String roomToolTask = '$_roomTool/task.webp';
  static const String roomToolShareEvent = '$_roomTool/share_event.webp';
  static const String roomToolHot = '$_roomTool/hot.webp';
  static const String roomToolGameOpen = '$_roomTool/game_open.webp';
  static const String roomToolGameClose = '$_roomTool/game_close.webp';
  static const String roomToolGameSwitch = 'assets/images/room/tool/game_switch.webp';
  static const String roomToolBan = '$_roomTool/ban.webp';

  static const String roomUserMicOn = '$_roomTool/mic_on.webp';
  static const String roomUserMicDown = '$_roomTool/mic_down.webp';
  static const String roomUserMicForbid = '$_roomTool/mic_forbid.webp';
  static const String roomUserMicForbidCancel = '$_roomTool/mic_forbid_cancel.webp';
  static const String roomUserTimer = '$_roomTool/timer.webp';
  static const String roomUserClear = '$_roomTool/clear.webp';
  static const String roomUserKick = '$_roomTool/kick.webp';
  static const String roomUserKnightKick = '$_roomTool/knight_kick.webp';
  static const String roomUserKnightBan = '$_roomTool/knight_ban.webp';
  static const String roomUserAdmin = '$_roomTool/admin.webp';
  static const String roomUserReport = '$_roomTool/report.webp';
  static const String roomUserBlock = '$_roomTool/block.webp';
  static const String roomUserWarn = '$_roomTool/warn.webp';
  static const String roomUserBan = '$_roomTool/ban.webp';
  static const String roomUserNumberCard = '$_roomTool/number_card.webp';
  static const String roomUserReveal = '$_roomTool/reveal.webp';
  static const String roomUserMore = '$_chat/chat_dm_more.svg';

  // ---------- 拍卖房（对齐 joyride auction/*） ----------
  static const String _auction = 'app_2_res/assets/images/room/auction';

  static const String auctionHost = '$_auction/host.webp';
  static const String auctionStar = '$_auction/star.webp';
  static const String auctionHeart = '$_auction/heart.webp';
  /// 出价排行皇冠：1 金 / 2 银 / 3 铜。
  static const String auctionCrown = 'assets/images/room/auction/crown_1.webp';
  static const String auctionCrown1 = auctionCrown;
  static const String auctionCrown2 = 'assets/images/room/auction/crown_2.webp';
  static const String auctionCrown3 = 'assets/images/room/auction/crown_3.webp';
  static const String auctionCoin = '$_auction/coin.webp';
  static const String auctionClock = '$_auction/clock.webp';
  static const String auctionPlus = '$_auction/plus_btn.webp';
  static const String auctionPriceTipsBg = '$_auction/price_tips_bg.webp';
  static const String auctionTimeBg = '$_auction/time_bg.webp';
  static const String auctionBidBtnBg = '$_auction/bid_btn_bg.webp';
  static const String auctionBidBg = '$_auction/bid_bg.webp';
  static const String auctionMicTipsBg = '$_auction/mic_tips_bg.webp';
  static const String auctionClose = '$_auction/close.webp';
  static const String auctionBossWheat = 'assets/images/room/auction/boss_wheat.png';
  static const String auctionSuccessBg = '$_auction/success_bg.webp';
  static const String auctionSuccessBgSmall = '$_auction/success_bg_small.webp';
  static const String auctionSuccessArrowBg = '$_auction/success_arrow_bg.webp';
  static const String auctionSuccessHeart = '$_auction/success_heart.webp';
  static const String auctionSuccessShadow = '$_auction/success_shadow.webp';
  static const String auctionBidFailBg = '$_auction/bid_fail_bg.webp';
  static const String auctionCircleClose = '$_auction/circle_close.webp';

  // ---------- CP 房（对齐 joyride room_cp） ----------
  static const String _cp = 'app_2_res/assets/images/room/cp';

  static const String cpMainBg = '$_cp/bg_cp_main.webp';
  static const String cpHeartBg = '$_cp/bg_cp_heart.pag';
  static const String cpStarBg = '$_cp/bg_cp_star.pag';
  static const String cpMicHeart1 = '$_cp/bg_cp_mic_heart1.webp';
  static const String cpMicHeart2 = '$_cp/bg_cp_mic_heart2.webp';
  static const String cpChooseTop = '$_cp/bg_cp_choose_top.webp';
  static const String cpHandsTop = '$_cp/bg_cp_hands_top.webp';
  static const String cpHandsTitle = '$_cp/bg_hands_title.webp';
  static const String cpChooseHeart = '$_cp/ic_cp_choose_heart.webp';
  static const String cpProgressEnd = '$_cp/ic_cp_progress_desc_end.webp';
  static const String cpHandsTitleArrow = '$_cp/ic_hands_title_arrow.webp';
  static const String cpStageIntroduce = '$_cp/cp_stage_change_introduce.pag';
  static const String cpStageChoose = '$_cp/cp_stage_change_choose.pag';
  static const String cpStageHands = '$_cp/cp_stage_change_hands.pag';
  static const String cpChooseChangeBg = '$_cp/cp_choose_change_bg.webp';
  static const String cpSelectBg = '$_cp/cp_select_bg.webp';
  static const String cpSelectNumberBg = '$_cp/cp_select_number_bg.png';
  static const String cpSelectNumberArrow = '$_cp/cp_select_number_arrow.png';
  static const String cpRankIcon = '$_cp/cp_rank_icon.png';
  static const String cpCountDown = '$_cp/cp_count_down_icon.webp';
  static const String cpRankItemBg = '$_cp/rank_cp_item_bg.webp';
  static const String cpRankCrown = '$_cp/rank_cp_item_crown.webp';
  static const String cpRankLineLeft = '$_cp/rank_cp_item_line_left.webp';
  static const String cpRankLineRight = '$_cp/rank_cp_item_line_right.webp';
  static const String cpRankLoveIcon = '$_cp/rank_cp_item_love_icon.webp';
  static const String cpRankLoveImg = '$_cp/rank_cp_item_love_img.webp';

  /// 授予关系弹窗背景。
  static const String cpAssignRelationBg = 'assets/images/room/cp/cp_assign_relation_bg.webp';

  /// 授予关系卡片背景。
  static const String cpAssignRelationCardBg = 'assets/images/room/cp/cp_assign_relation_card_bg.webp';

  /// 心动排行榜背景。
  static const String cpHeartRankBg = 'assets/images/room/cp/cp_heart_rank_bg.webp';

  /// 翅膀装饰卡片（授予关系 / 排行榜）。
  static const String cpWingCard = 'assets/images/room/cp/cp_wing_card.webp';

  /// 带翅爱心图标。
  static const String cpHeartWing = 'assets/images/room/cp/ic_cp_heart_wing.webp';

  /// 心动榜第 1 名皇冠。
  static const String cpRankNo1 = 'assets/images/room/cp/rank_cp_no1.webp';

  /// 装饰左翅。
  static const String cpWingLeft = 'assets/images/room/cp/ic_cp_wing_left.webp';

  /// 装饰右翅。
  static const String cpWingRight = 'assets/images/room/cp/ic_cp_wing_right.webp';

  // ---------- 房间转盘（对齐 joyride room_turntable） ----------
  static const String _turntable = 'app_2_res/assets/images/room/turntable';

  static const String turntableBg = '$_turntable/turn_bg.webp';
  static const String turntableStart = '$_turntable/turn_start.webp';
  static const String turntableLight = '$_turntable/turn_light.webp';
  static const String turntableHide = '$_turntable/turn_hide.webp';
  static const String turntableClose = '$_turntable/turn_close.webp';
  static const String turntableEntry = '$_turntable/turn_entry.webp';

  // ---------- Romance / 21 日亲密之旅（对齐 joyride common/romance） ----------
  static const String _romance = 'app_2_res/assets/images/romance';

  static const String romanceAlertBg = '$_romance/alert_bg.webp';
  static const String romanceTitleBg = '$_romance/title_bg.webp';
  static const String romanceRelationBg = '$_romance/relation_bg.webp';
  static const String romanceRelationBg2 = '$_romance/relation_bg2.webp';
  static const String romanceHeart = '$_romance/heart.webp';
  static const String romanceNoticeBg = '$_romance/notice_bg.webp';
  static const String romanceJoinBg = '$_romance/join_bg.webp';
  static const String romanceJoinBtn = '$_romance/join_btn.webp';
  static const String romanceJoinTips = '$_romance/join_tips.webp';
  static const String romanceJoinTitle = '$_romance/title_v1.webp';
  static const String romanceChatBg = 'assets/images/romance/chat_bg_v2.webp';
  static const String romanceGiftBg = '$_romance/gift_bg.webp';
  static const String romanceGiftBgSelect = '$_romance/gift_bg_select.webp';
  static const String romanceClaimTips = '$_romance/claim_tips.webp';
  static const String romanceHeartPoint = '$_romance/heart_point.webp';
  static const String romanceCardBg = '$_romance/card_bg.webp';
  static const String romanceCard = '$_romance/card.webp';
  static const String romanceCardTitle = '$_romance/card_title.webp';
  static const String romanceCardPag = '$_romance/card.pag';
  static const String romanceCardSuccessBg = '$_romance/card_success_bg.webp';
  static const String romanceCardSuccessTitle = '$_romance/card_success_title.webp';
  static const String romanceCardTipsBg = '$_romance/card_tips_bg.webp';
  static const String romanceHand = '$_romance/hand.webp';
  static const String romanceInviteTipsMp3 = 'assets/images/romance/invite_tips.MP3';

  static String romanceLevel(int level) => '$_romance/level_$level.webp';
}

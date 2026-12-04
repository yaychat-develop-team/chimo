import 'package:chimo/common/widgets/line_loading_bar.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/app_input.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/utils/time_fmt.dart';
import '../logic/im_search_logic.dart';
import '../model/conversation_model.dart';
import '../model/im_search_hit.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// IM 搜索：会话昵称 + 近 30 天文本消息（对齐 forya ImSearchPage 逻辑，页面样式不追求还原）。
class ImSearchPage extends StatefulWidget {
  const ImSearchPage({super.key, this.scopeConversation});

  /// 搜索范围：非空 = 只搜这一个会话（私聊「更多 → Search」）。
  final ConversationModel? scopeConversation;

  @override
  State<ImSearchPage> createState() => _ImSearchPageState();
}

class _ImSearchPageState extends State<ImSearchPage> {
  /// 搜索、历史记录、环信本地库查询都在 [ImSearchLogic]。
  /// 页面自持 Controller：没有现成实例就自己 put、自己收。
  late final ImSearchLogic logic;
  bool _ownsController = false;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<ImSearchLogic>()) {
      logic = Get.find<ImSearchLogic>();
    } else {
      logic = Get.put(ImSearchLogic(scopeConversation: widget.scopeConversation));
      _ownsController = true;
    }
    // 历史记录由 Controller 的 onReady（首帧后）读，这里只抢焦点。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    if (_ownsController && Get.isRegistered<ImSearchLogic>()) {
      Get.delete<ImSearchLogic>();
    }
    super.dispose();
  }

  void _openHistoryHit(ImSearchConvHit hit) {
    if (hit.messages.length == 1) {
      logic.openChat(hit.conversation);
      return;
    }
    // （`app_pages.dart` import 不到它）。– 把聊天页拆开、这个类公开化之后再收。
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ImSearchMsgListPage(keyword: logic.keyword.value, hit: hit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: _buildTopBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() => LineLoadingBar(visible: logic.searching.value)),
          Expanded(child: Obx(_buildBody)),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
        child: Row(
          children: [
            Expanded(
              child:
                  CmWidget(
                        child: Row(
                          children: [
                            Chimo.image(
                              AppAssets.msgSearch,
                              width: 18,
                              height: 18,
                              color: AppColors.gray6E6E6E,
                              fit: BoxFit.contain,
                            ),
                            10.hGap,
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                style: const TextStyle(color: AppColors.white, fontSize: 15),
                                cursorColor: AppColors.green1BBA77,
                                textInputAction: TextInputAction.search,
                                inputFormatters: [LengthLimitingTextInputFormatter(64)],
                                decoration: AppInputDecoration(
                                  isDense: true,
                                  hintText: logic.scoped
                                      ? 'Search messages'
                                      : 'Search contacts or messages',
                                  hintStyle: const TextStyle(
                                    color: AppColors.gray6E6E6E,
                                    fontSize: 15,
                                  ),
                                ),
                                onChanged: logic.onChanged,
                                onSubmitted: (v) => logic.submit(v),
                              ),
                            ),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _controller,
                              builder: (context, value, _) {
                                if (value.text.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return CmWidget(
                                  child: const Icon(
                                    Icons.close,
                                    size: 18,
                                    color: AppColors.gray6E6E6E,
                                  ),
                                ).setOnTap(() {
                                  _controller.clear();
                                  logic.onChanged('');
                                });
                              },
                            ),
                          ],
                        ),
                      )
                      .setSize(height: 44)
                      .setPadding(const EdgeInsets.symmetric(horizontal: 14))
                      .setRadius(22)
                      .setBorder(Border.all(color: AppColors.gray333333)),
            ),
            CmButton(
              CMText.text('Cancel').setSize(14).setWeight(.w500).setColor(AppColors.gray9A9A9A),
              padding: const EdgeInsets.all(12),
              onTap: () => AppJumper.back(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (logic.showIndex.value) {
      case 1:
        return Center(
          child: CMText.text(
            'Sorry. No relevant content.',
          ).setSpSize(14).setColor(AppColors.gray9A9A9A),
        );
      case 2:
        return _buildResults();
      default:
        return _buildHistoryPanel();
    }
  }

  Widget _buildHistoryPanel() {
    // `.toList()` 不是多余的：这里在 Obx 的 builder 里读一次才算订阅。
    final history = logic.history.toList();
    if (history.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: CMText.text('Search history').setSpSize(13).setColor(AppColors.gray9A9A9A),
            ),
            CmWidget(
              child: CMText.text('Clear').setSpSize(13).setColor(AppColors.gray6E6E6E),
            ).setOnTap(logic.clearHistory),
          ],
        ),
        12.vGap,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: history.map((h) {
            return GestureDetector(
              onTap: () {
                _controller.text = h;
                _controller.selection = TextSelection.collapsed(offset: h.length);
                logic.search(h);
              },
              onLongPress: () => logic.removeHistory(h),
              child: CmWidget(child: CMText.text(h).setSpSize(13))
                  .setPadding(const EdgeInsets.symmetric(horizontal: 12, vertical: 8))
                  .setBackground(AppColors.black1C1C1E)
                  .setRadius(16),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final keyword = logic.keyword.value;
    if (logic.scoped) {
      final scopedMsgs = logic.scopedMsgs.toList();
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: scopedMsgs.length + 1,
        separatorBuilder: (_, _) => 8.vGap,
        itemBuilder: (context, index) {
          if (index == 0) {
            return CMText.text('Related chat records').setSpSize(14).setColor(AppColors.gray9A9A9A);
          }
          final hit = scopedMsgs[index - 1];
          return _MsgRow(keyword: keyword, hit: hit, onTap: () => logic.openChat(hit.conversation));
        },
      );
    }

    final contacts = logic.contacts.toList();
    final historyHits = logic.historyHits.toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (contacts.isNotEmpty) ...[
          CMText.text('Contacts').setSpSize(14),
          8.vGap,
          ...contacts.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ContactRow(conversation: c, onChat: () => logic.openChat(c)),
            ),
          ),
          12.vGap,
        ],
        if (historyHits.isNotEmpty) ...[
          CMText.text('Chat history').setSpSize(14),
          8.vGap,
          ...historyHits.map(
            (hit) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _HistoryRow(hit: hit, onTap: () => _openHistoryHit(hit)),
            ),
          ),
        ],
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.conversation, required this.onChat});

  final ConversationModel conversation;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          Chimo.image(
            conversation.avatarUrl,
            fallbackAsset: conversation.avatarAsset,
            width: 42,
            height: 42,
            circle: true,
            fit: BoxFit.cover,
            fadeIn: Duration.zero,
          ),
          12.hGap,
          Expanded(
            child: CMText.text(
              conversation.title,
            ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
          ),
          CmButton(
            CMText.text('Chat').setSize(14).setWeight(.w500).setColor(AppColors.green1BBA77),
            padding: const EdgeInsets.all(12),
            onTap: onChat,
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.hit, required this.onTap});

  final ImSearchConvHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = hit.messages.length;
    return CmWidget(
      child: Row(
        children: [
          ClipOval(
            child: Chimo.image(
              hit.conversation.avatarUrl,
              fallbackAsset: hit.conversation.avatarAsset,
              width: 42,
              height: 42,
              fit: BoxFit.cover,
              fadeIn: Duration.zero,
            ),
          ),
          12.hGap,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CMText.text(
                  hit.conversation.title,
                ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                4.vGap,
                CMText.text(count == 1 ? hit.messages.first.text : '$count related messages')
                    .setSpSize(12)
                    .setColor(AppColors.gray9A9A9A)
                    .setMaxLines(1)
                    .setOverflow(.ellipsis),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.gray6E6E6E),
        ],
      ),
    ).setSize(height: 64).setOnTap(onTap);
  }
}

class _MsgRow extends StatelessWidget {
  const _MsgRow({required this.keyword, required this.hit, required this.onTap});

  final String keyword;
  final ImSearchMsgHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ms = hit.message.serverTime;
    return CmWidget(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(
            child: Chimo.image(
              hit.conversation.avatarUrl,
              fallbackAsset: hit.conversation.avatarAsset,
              width: 42,
              height: 42,
              fit: BoxFit.cover,
              fadeIn: Duration.zero,
            ),
          ),
          12.hGap,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CMText.text(
                        hit.conversation.title,
                      ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                    ),
                    if (ms > 0)
                      CMText.text(
                        TimeFmt.chatListPreview(ms),
                      ).setSpSize(11).setColor(AppColors.gray6E6E6E),
                  ],
                ),
                4.vGap,
                _HighlightText(text: hit.text, keyword: keyword),
              ],
            ),
          ),
        ],
      ),
    ).setPadding(const EdgeInsets.symmetric(vertical: 8)).setOnTap(onTap);
  }
}

class _HighlightText extends StatelessWidget {
  const _HighlightText({required this.text, required this.keyword});

  final String text;
  final String keyword;

  @override
  Widget build(BuildContext context) {
    if (keyword.isEmpty) {
      return CMText.text(
        text,
      ).setSpSize(13).setColor(AppColors.gray9A9A9A).setMaxLines(2).setOverflow(.ellipsis);
    }
    final lower = text.toLowerCase();
    final key = keyword.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final i = lower.indexOf(key, start);
      if (i < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (i > start) {
        spans.add(TextSpan(text: text.substring(start, i)));
      }
      spans.add(
        TextSpan(
          text: text.substring(i, i + keyword.length),
          style: const TextStyle(color: AppColors.green1BBA77),
        ),
      );
      start = i + keyword.length;
    }
    return Text.rich(
      TextSpan(
        style: const TextStyle(color: AppColors.gray9A9A9A, fontSize: 13),
        children: spans,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _ImSearchMsgListPage extends StatelessWidget {
  const _ImSearchMsgListPage({required this.keyword, required this.hit});

  final String keyword;
  final ImSearchConvHit hit;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(title: hit.conversation.title),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: hit.messages.length,
        separatorBuilder: (_, _) => 4.vGap,
        itemBuilder: (context, index) {
          final msg = hit.messages[index];
          return _MsgRow(
            keyword: keyword,
            hit: msg,
            onTap: () {
              AppJumper.toChat(hit.conversation.id, preview: hit.conversation);
            },
          );
        },
      ),
    );
  }
}

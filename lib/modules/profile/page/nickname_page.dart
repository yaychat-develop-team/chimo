import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_input.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../app/app_jumper.dart';
import '../../../common/utils/app_toast.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 编辑昵称页。
class NicknamePage extends StatefulWidget {
  const NicknamePage({super.key, this.initialText = '', this.showRules = false});

  final String initialText;

  /// 曾编辑过一次后再次进入时展示规则。
  final bool showRules;

  static const int maxLength = 20;

  static const String rulesText =
      'The number of times you can modify your nickname each calendar '
      'month is calculated based on your current account status in '
      'real-time. Your nickname must comply with relevant laws, '
      'regulations, and rules. It will be effective only after passing '
      'the review, and the review result will be delivered through '
      'system messages. Once it becomes effective, your modification '
      'opportunity will be deducted. If your modified nickname is found '
      'to violate the rules during administrator\'s review, it will be '
      'reset. Please be cautious when making changes.';

  @override
  State<NicknamePage> createState() => _NicknamePageState();
}

class _NicknamePageState extends State<NicknamePage> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
      _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onConfirm() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      AppToast.error('Please enter a nickname');
      return;
    }
    AppJumper.back(result: text);
  }

  @override
  Widget build(BuildContext context) {
    final length = _controller.text.characters.length;

    return AppScaffold(
      appBar: AppNavBar(
        title: 'Nickname',
        trailing: CmButton(
          CMText.text('Confirm').setSpSize(16).setWeight(.w600).setColor(AppColors.green1BBA77),
          padding: const EdgeInsets.all(12),
          onTap: _onConfirm,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child:
                CmWidget(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              maxLength: NicknamePage.maxLength,
                              buildCounter:
                                  (_, {required currentLength, required isFocused, maxLength}) =>
                                      const SizedBox.shrink(),
                              onChanged: (_) => setState(() {}),
                              style: CMText.field,
                              cursorColor: AppColors.green1BBA77,
                              decoration: const AppInputDecoration(
                                isCollapsed: true,
                                hintText: 'Enter nickname',
                                hintStyle: TextStyle(color: AppColors.gray8A8A8A, fontSize: 16),
                              ),
                            ),
                          ),
                          if (_controller.text.isNotEmpty)
                            CmWidget(
                              child: Chimo.image(AppAssets.closeCircle, width: 18, height: 18),
                            ).setOnTap(() {
                              _controller.clear();
                              setState(() {});
                            }),
                        ],
                      ),
                    )
                    .setSize(height: 52)
                    .setPadding(const EdgeInsets.symmetric(horizontal: 16))
                    .setBackground(AppColors.black2A2A2A)
                    .setRadius(26),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: CMText.text(
                    'It will be displayed after review.',
                  ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray6E6E6E),
                ),
                CMText.text(
                  '$length/${NicknamePage.maxLength}',
                ).setSpSize(12).setWeight(.w400).setColor(AppColors.gray6E6E6E),
              ],
            ),
          ),
          if (widget.showRules)
            Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CMText.text(
                    'Nickname Modification Rules:',
                  ).setSpSize(13).setWeight(.w600).setColor(AppColors.gray6E6E6E).setHeight(1.4),
                  8.vGap,
                  CMText.text(
                    NicknamePage.rulesText,
                  ).setSpSize(13).setWeight(.w400).setColor(AppColors.gray6E6E6E).setHeight(1.5),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_input.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 添加用户页：按用户 ID 或昵称搜索（消息搜索入口）。
class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // 进入时自动聚焦，对齐设计中的光标状态。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(title: 'Add'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                              cursorWidth: 1.5,
                              textInputAction: TextInputAction.search,
                              inputFormatters: [LengthLimitingTextInputFormatter(64)],
                              decoration: const AppInputDecoration(
                                isDense: true,
                                hintText: 'Search by User ID or Nickname',
                                hintStyle: TextStyle(color: AppColors.gray6E6E6E, fontSize: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .setSize(height: 48)
                    .setPadding(const EdgeInsets.symmetric(horizontal: 14))
                    .setRadius(24)
                    .setBorder(Border.all(color: AppColors.gray333333)),
          ),
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

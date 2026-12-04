import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:flutter/material.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_input.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/cm_utils.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 手机登录页（与邮箱登录同款背景）。
class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool get _valid => CmUtils.chinaMobilePattern.hasMatch(_phoneController.text.trim());

  String? get _errorText {
    final value = _phoneController.text.trim();
    if (value.isEmpty || value.length < 11) return null;
    if (!_valid) return 'Please enter a valid phone number';
    return null;
  }

  void _login() {
    final value = _phoneController.text.trim();
    if (!_valid) {
      AppToast.error('Please enter a valid phone number');
      return;
    }
    // 先进入验证码页。测试服短信通道不可用时仍可输入验证码。
    AppJumper.toVerify(CmUtils.digitsOnly(value));
  }

  @override
  Widget build(BuildContext context) {
    final errorText = _errorText;
    return AppScaffold(
      backgroundColor: AppColors.black111111,
      appBar: AppNavBar(),
      backdrop: Chimo.image(
        AppAssets.homeTopBg,
        width: double.infinity,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            28.vGap,
            CMText.text('Welcome Back!').setSpSize(32).setWeight(.w800).setHeight(1.2),
            10.vGap,
            CMText.text(
              'Enter your phone number to begin your journey.',
            ).setSpSize(15).setWeight(.w400).setColor(AppColors.grayB0B0B0),
            28.vGap,
            Row(
              children: [
                CmWidget()
                    .setChild(
                      CMText.text(
                        '+86',
                      ).setSpSize(16).setWeight(.w500).setColor(AppColors.gray8A8A8A),
                    )
                    .setSize(height: 54)
                    .setPadding(EdgeInsets.symmetric(horizontal: 16))
                    .setBackground(AppColors.black2A2A2A)
                    .setAlignment(.center)
                    .setRadius(27),
                10.hGap,
                Expanded(
                  child: CmInputText(
                    controller: _phoneController,
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    backgroundColor: AppColors.black2A2A2A,
                    borderColor: AppColors.black2A2A2A,
                    borderRadius: BorderRadius.circular(27),
                    keyboardType: TextInputType.phone,
                    onTextChanged: (_) => setState(() {}),
                    showDelete: false,
                    divider: false,
                    cursorColor: AppColors.green1CFF8A,
                    textStyle: CMText.field,
                    hintText: 'Please enter your phone number.',
                    hintStyle: const TextStyle(
                      color: AppColors.gray8A8A8A,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (errorText != null) ...[
              8.vGap,
              CMText.text(errorText).setSpSize(13).setWeight(.w400).setColor(AppColors.redE44E50),
            ],
            20.vGap,
            CmButton.primary
                .setChild(CMText.button('Get Verification Code'))
                .setOnTap(_login)
                .setEnabled(_valid),
          ],
        ),
      ),
    );
  }
}

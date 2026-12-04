import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

import '../../../common/constants/app_assets.dart';
import '../logic/bind_email_logic.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_input.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/utils/chimo.dart';

/// 邮箱页：登录与绑定共用的 Welcome Back 流程。
class BindEmailPage extends GetView<BindEmailLogic> {
  const BindEmailPage({super.key});

  static const Color _green = AppColors.green1CFF8A;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canSubmit = controller.canSubmit;
      return AppScaffold(
        backgroundColor: AppColors.black111111,
        appBar: AppNavBar(),
        backdrop: Chimo.image(
          AppAssets.homeTopBg,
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
                'Enter your email to begin your journey.',
              ).setSpSize(15).setWeight(.w400).setColor(AppColors.grayB0B0B0),
              28.vGap,
              CmWidget(
                    child: TextField(
                      controller: controller.input,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      style: CMText.field,
                      cursorColor: _green,
                      decoration: const AppInputDecoration(
                        isDense: true,
                        hintText: 'Enter your Email',
                        hintStyle: TextStyle(
                          color: AppColors.gray8A8A8A,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .setSize(height: 54)
                  .setPadding(const EdgeInsets.symmetric(horizontal: 16))
                  .setAlignment(Alignment.centerLeft)
                  .setBackground(AppColors.black2A2A2A)
                  .setRadius(27),
              20.vGap,
              CmButton(
                CMText.text(
                  'Get Verification Code',
                ).setSpSize(17).setWeight(.w700).setColor(Colors.black),
                height: 54,
                width: double.infinity,
                background: _green,
                borderRadius: BorderRadius.circular(27),
                enabled: canSubmit && !controller.sending.value,
                onTap: controller.getCode,
              ),
            ],
          ),
        ),
      );
    });
  }
}

class BindEmailCodePage extends GetView<EmailCodeLogic> {
  const BindEmailCodePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Obx(() {
      final canVerify = controller.canVerify;
      return AppScaffold(
        backgroundColor: AppColors.black111111,
        appBar: AppNavBar(),
        backdrop: Chimo.image(
          AppAssets.homeTopBg,
          width: screenWidth,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              28.vGap,
              CMText.text('Check your email!').setSpSize(32).setWeight(.w800).setHeight(1.2),
              12.vGap,
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    color: AppColors.grayB0B0B0,
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w400,
                  ),
                  children: [
                    const TextSpan(text: 'We just sent a magic key to '),
                    TextSpan(
                      text: controller.email,
                      style: const TextStyle(
                        color: AppColors.green1CFF8A,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(text: '. Enter it below to meet your crew.'),
                  ],
                ),
              ),
              28.vGap,
              CmWidget(
                    child: TextField(
                      controller: controller.input,
                      focusNode: controller.focusNode,
                      keyboardType: TextInputType.number,
                      maxLength: EmailCodeLogic.codeLength,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: CMText.field.copyWith(letterSpacing: 2),
                      cursorColor: AppColors.green1CFF8A,
                      decoration: const AppInputDecoration(
                        isDense: true,
                        counterText: '',
                        hintText: 'Enter 6-digit code',
                        hintStyle: TextStyle(
                          color: AppColors.gray8A8A8A,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  )
                  .setSize(height: 54)
                  .setPadding(const EdgeInsets.symmetric(horizontal: 16))
                  .setAlignment(Alignment.centerLeft)
                  .setBackground(AppColors.black2A2A2A)
                  .setRadius(27),
              20.vGap,
              CmButton(
                CMText.text(
                  'Verify & Continue',
                ).setSpSize(17).setWeight(.w700).setColor(Colors.black),
                height: 54,
                width: double.infinity,
                background: AppColors.green1CFF8A,
                borderRadius: BorderRadius.circular(27),
                enabled: canVerify && !controller.verifying.value,
                onTap: controller.verify,
              ),
              22.vGap,
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CMText.text("Didn't receive it? ").setSpSize(14).setWeight(.w400),
                  CmWidget(
                    child:
                        CMText.text(
                              controller.canResend
                                  ? 'Resend code'
                                  : 'Resend code (${controller.resendLeft.value}s)',
                            )
                            .setSpSize(14)
                            .setWeight(.w600)
                            .setColor(
                              controller.canResend
                                  ? AppColors.green1CFF8A
                                  : AppColors.green1CFF8A.withValues(alpha: 0.7),
                            ),
                  ).setOnTap(controller.canResend ? controller.resend : null),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

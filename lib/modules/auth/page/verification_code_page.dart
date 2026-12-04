import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:chimo/common/theme/cm_widget.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/widgets/app_loading.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../logic/verification_logic.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 手机验证码页（原六格 UI，背景与邮箱登录同款）。
///
/// [VerificationLogic] 由路由 binding 注入，输入框和发码都在 logic 里。
class VerificationCodePage extends GetView<VerificationLogic> {
  const VerificationCodePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: AppColors.black111111,
      appBar: AppNavBar(),
      backdrop: Chimo.image(
        AppAssets.homeTopBg,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CMText.text(
                  'Please enter the verification code',
                ).setSpSize(26).setWeight(.w700).setHeight(1.25),
                12.vGap,
                CMText.text(
                  'The verification code has been sent to your phone number below.',
                ).setSpSize(14).setWeight(.w400).setColor(AppColors.grayB0B0B0).setHeight(1.4),
                16.vGap,
                CMText.text(controller.maskedPhone).setSpSize(22).setWeight(.w700),
                36.vGap,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => controller.focusNode.requestFocus(),
                  child: Obx(() {
                    final code = controller.code.value;
                    final submitting = controller.submitting.value;
                    return Stack(
                      children: [
                        Row(
                          spacing: 8,
                          children: List.generate(VerificationLogic.codeLength, (i) {
                            return Expanded(
                              child:
                                  CmWidget(
                                        child: CMText.text(
                                          i < code.length ? code[i] : '',
                                        ).setSpSize(22).setWeight(.w600),
                                      )
                                      .setSize(height: 52)
                                      .setAlignment(Alignment.center)
                                      .setBackground(AppColors.black2A2A2A)
                                      .setRadius(12)
                                      .setBorder(
                                        (i == code.length && !submitting)
                                            ? Border.all(color: AppColors.green1CFF8A, width: 1.5)
                                            : Border.all(color: Colors.transparent, width: 1.5),
                                      ),
                            );
                          }),
                        ),
                        Opacity(
                          opacity: 0,
                          child: TextField(
                            controller: controller.input,
                            focusNode: controller.focusNode,
                            keyboardType: TextInputType.number,
                            autofocus: true,
                            enabled: !submitting,
                            showCursor: false,
                            enableInteractiveSelection: false,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(VerificationLogic.codeLength),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                22.vGap,
                Obx(() {
                  final canResend = controller.canResend;
                  return Row(
                    // crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CMText.text("Didn't receive it? ").setSpSize(14).setWeight(.w400),
                      CmButton(
                        CMText.text(
                              canResend
                                  ? 'Resend code'
                                  : 'Resend code (${controller.resendLeft.value}s)',
                            )
                            .setSpSize(14)
                            .setWeight(.w600)
                            .setColor(
                              canResend
                                  ? AppColors.green1CFF8A
                                  : AppColors.green1CFF8A.withValues(alpha: 0.7),
                            ),
                        onTap: canResend ? () => controller.send() : null,
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          Positioned.fill(
            child: Obx(
              () => controller.submitting.value ? const AppLoading() : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

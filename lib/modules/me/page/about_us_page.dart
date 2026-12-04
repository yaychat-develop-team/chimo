import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/constants/app_links.dart';
import '../logic/about_us_logic.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/widgets/app_webview_page.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/utils/app_toast.dart';

/// About Us — layout/behavior aligned with forya [AboutPage].
class AboutUsPage extends StatefulWidget {
  const AboutUsPage({
    super.key,
    this.fallbackVersion = '1.0.0',
    this.fallbackWebsite = AppLinks.officialWebsite,
  });

  final String fallbackVersion;
  final String fallbackWebsite;

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  late final AboutUsLogic logic;
  late final String _websiteUrl;

  static const _websiteGreen = AppColors.greenC7EF4C;

  @override
  void initState() {
    super.initState();
    _websiteUrl = widget.fallbackWebsite;
    logic = Get.put(
      AboutUsLogic(
        fallbackVersion: widget.fallbackVersion,
        fallbackWebsite: widget.fallbackWebsite,
      ),
    );
  }

  @override
  void dispose() {
    Get.delete<AboutUsLogic>();
    super.dispose();
  }

  Future<void> _checkUpdate() async {
    final message = await logic.checkUpdateMessage();
    if (!mounted || message.isEmpty) return;
    AppToast.error(message);
  }

  Future<void> _openWebsite() async {
    final url = logic.websiteUrl(_websiteUrl);
    if (!mounted) return;
    await AppWebViewPage.open(context, url: url, title: 'Official Website');
  }

  Future<void> _openAgreement({required String title, required String url}) {
    return AppWebViewPage.open(context, url: url, title: title);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AppScaffold(
        appBar: AppNavBar(title: 'About Us'),
        body: Column(
          children: [
            103.vGap,
            Chimo.image(AppAssets.aboutLogo, width: 72, height: 72, fit: BoxFit.contain),
            14.vGap,
            Chimo.image(
              AppAssets.titleLogo,
              width: 82,
              height: 20,
              fit: BoxFit.contain,
              error: CMText.text('Chimo').setSpSize(18).setWeight(.w700),
            ),
            10.vGap,
            if (logic.version.value.isNotEmpty)
              CmWidget(
                child: CMText.text(
                  'Current version: ${logic.version.value}',
                ).setSpSize(12).setWeight(.w400).setColor(Colors.white.withValues(alpha: 0.7)),
              ).setOnTap(_checkUpdate),
            36.vGap,
            CmWidget(
                  child: Column(
                    children: [
                      _AboutItem(
                        title: 'Official Website',
                        subDesc: _websiteUrl,
                        subDescColor: _websiteGreen,
                        onTap: _openWebsite,
                      ),
                      _AboutItem(
                        title: 'User ServiceAgreement',
                        onTap: () => _openAgreement(
                          title: 'User Service Agreement',
                          url: AppLinks.userAgreement,
                        ),
                      ),
                      _AboutItem(
                        title: 'Privacy Agreement',
                        onTap: () => _openAgreement(
                          title: 'Privacy Agreement',
                          url: AppLinks.privacyAgreement,
                        ),
                      ),
                    ],
                  ),
                )
                .setMargin(const EdgeInsets.symmetric(horizontal: 16))
                .setPadding(const EdgeInsets.symmetric(vertical: 4, horizontal: 16))
                .setBackground(Colors.white10)
                .setRadius(12),
            36.vGap,
            CMText.text('Copyright ©2025 All rights reserved for Chimo')
                .setSpSize(12)
                .setWeight(.w400)
                .setColor(Colors.white.withValues(alpha: 0.54))
                .setTextAlign(.center),
          ],
        ),
      ),
    );
  }
}

class _AboutItem extends StatelessWidget {
  const _AboutItem({required this.title, this.subDesc = '', this.subDescColor, this.onTap});

  final String title;
  final String subDesc;
  final Color? subDescColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasLink = subDesc.isNotEmpty;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: CmWidget(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Title fills left; may wrap. Link / arrow stay on the right.
            Expanded(
              child: CMText.text(title)
                  .setColor(AppColors.white)
                  .setSpSize(14)
                  .setWeight(FontWeight.w600)
                  .setSoftWrap(true),
            ),
            8.hGap,
            if (!hasLink)
              Chimo.image(
                AppAssets.mineArrow,
                width: 7,
                height: 12,
                color: Colors.white.withValues(alpha: 0.55),
              )
            else
              CMText.text(subDesc)
                  .setColor(subDescColor ?? AppColors.green1BBA77)
                  .setSpSize(14)
                  .setWeight(FontWeight.w400)
                  .setSoftWrap(false)
                  .setMaxLines(1)
                  .setTextAlign(TextAlign.right),
          ],
        ),
      ).setPadding(EdgeInsets.symmetric(vertical: hasLink ? 8 : 0)).setOnTap(onTap),
    );
  }
}

import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';

import '../../../app/app_config.dart';
import '../../../app/chimo_api.dart';
import '../../../app/network/config/api_store.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/theme/app_input.dart';
import '../../../app/app_jumper.dart';
import '../../../common/utils/app_toast.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 调试页：服务端环境 / 开关 / 代理与快捷入口。
class DebugPage extends StatefulWidget {
  const DebugPage({super.key});

  @override
  State<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends State<DebugPage> {
  ApiEnvironment _env = AppConfig.environment;
  bool _http2 = true;
  bool _pb = true;
  bool _saving = false;
  final TextEditingController _midDomainController = TextEditingController();
  final TextEditingController _h5Controller = TextEditingController();
  final TextEditingController _roomIdController = TextEditingController();

  @override
  void dispose() {
    _midDomainController.dispose();
    _h5Controller.dispose();
    _roomIdController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    AppToast.info(message);
  }

  Future<void> _saveAndRestart() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ApiStore.save(_env);
      final ping = await ChimoApis.user.pingOpen(open: false);
      if (!mounted) return;
      _toast(
        'Saved → ${AppConfig.baseUrl}\n'
        '${ping.success ? 'OK' : ping.message} (${ping.code})',
      );
    } catch (error) {
      if (!mounted) return;
      _toast('Save failed: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.isDebug) {
      return AppScaffold(
        appBar: AppNavBar(title: 'Debug page'),
        backgroundColor: Colors.white,
        body: Center(
          child: CMText.text(
            'Not available in production build.',
          ).setSpSize(14).setColor(AppColors.gray8A8A8A),
        ),
      );
    }

    return AppScaffold(
      appBar: AppNavBar(title: 'Debug page'),
      backgroundColor: Colors.white,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _SectionHeader(
            title: 'Server environment',
            actionLabel: _saving ? 'Saving…' : 'Save & restart',
            onAction: _saveAndRestart,
          ),
          8.vGap,
          if (!AppConfig.isDebug)
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: CMText.text(
                'Official build: environment is locked to Production.',
              ).setSpSize(13).setColor(AppColors.gray8A8A8A),
            ),
          _EnvOption(
            selected: _env == ApiEnvironment.production,
            title: 'Production',
            subtitle: 'api.echimo.com/api/v1',
            onTap: AppConfig.isDebug
                ? () => setState(() => _env = ApiEnvironment.production)
                : null,
          ),
          _EnvOption(
            selected: _env == ApiEnvironment.test,
            title: 'Test environment',
            subtitle: 'test-api.echimo.com/api/v1',
            onTap: AppConfig.isDebug ? () => setState(() => _env = ApiEnvironment.test) : null,
          ),
          _EnvOption(
            selected: _env == ApiEnvironment.local,
            title: 'Local host',
            subtitle: '127.0.0.1:8080/api/v1',
            subtitleMuted: true,
            onTap: AppConfig.isDebug ? () => setState(() => _env = ApiEnvironment.local) : null,
          ),
          6.vGap,
          _ToggleRow(label: 'http2', value: _http2, onChanged: (v) => setState(() => _http2 = v)),
          _ToggleRow(label: 'pb', value: _pb, onChanged: (v) => setState(() => _pb = v)),
          _NavRow(
            label: 'Proxy config',
            onTap: () {
              AppJumper.toDebugProxy();
            },
          ),
          _InputActionRow(
            label: 'Platform domain',
            controller: _midDomainController,
            action: _GreenCapsuleButton(label: 'Save & restart', onTap: _saveAndRestart),
          ),
          _InputActionRow(
            label: 'H5 jump',
            controller: _h5Controller,
            action: _GreenCircleButton(label: 'Jump', onTap: () => _toast('H5 jump')),
          ),
          _InputActionRow(
            label: 'Voice room',
            controller: _roomIdController,
            action: _GreenCircleButton(
              label: 'Enter',
              onTap: () {
                final rid = int.tryParse(_roomIdController.text.trim()) ?? 0;
                if (rid <= 0) {
                  _toast('Enter a room id');
                  return;
                }
                AppJumper.toRoom(rid);
              },
            ),
          ),
          _NavRow(
            label: 'Ping test API',
            onTap: () async {
              try {
                final ping = await ChimoApis.user.pingOpen();
                _toast(
                  '${AppConfig.baseUrl}\n'
                  '${ping.success ? 'OK' : ping.message} (${ping.code})',
                );
              } catch (error) {
                _toast('Ping failed: $error');
              }
            },
          ),
          _NavRow(label: 'Jump test', onTap: () => _toast('Jump test')),
          _NavRow(label: 'Create chat group', onTap: () => _toast('Create chat group')),
          _NavRow(label: 'Message push banner', onTap: () => _toast('Message push banner')),
          _NavRow(label: 'Test push', onTap: () => _toast('Test push')),
          _NavRow(label: 'Global popup', onTap: () => _toast('Global popup')),
          _NavRow(label: 'Global floating banner', onTap: () => _toast('Global floating banner')),
          _NavRow(label: 'Room entry banner', onTap: () => _toast('Room entry banner')),
          _NavRow(label: 'Test log upload', onTap: () => _toast('Test log upload')),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.actionLabel, required this.onAction});

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CMText.text(title).setSpSize(16).setWeight(.w600).setColor(Colors.black),
        const Spacer(),
        CmWidget(
          child: CMText.text(
            actionLabel,
          ).setSpSize(15).setWeight(.w600).setColor(AppColors.green1CFF8A),
        ).setOnTap(onAction),
      ],
    );
  }
}

class _EnvOption extends StatelessWidget {
  const _EnvOption({
    required this.selected,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.subtitleMuted = false,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool subtitleMuted;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: _RadioDot(selected: selected),
          ),
          12.hGap,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CMText.text(title).setSpSize(16).setWeight(.w500).setColor(Colors.black),
                2.vGap,
                CMText.text(subtitle)
                    .setSpSize(13)
                    .setWeight(.w400)
                    .setColor(subtitleMuted ? AppColors.grayB0B0B0 : AppColors.gray8A8A8A),
              ],
            ),
          ),
        ],
      ),
    ).setPadding(const EdgeInsets.symmetric(vertical: 10)).setOnTap(onTap);
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.gray8A8A8A : AppColors.grayC8C8C8,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(color: AppColors.gray8A8A8A, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          CMText.text(label).setSpSize(16).setWeight(.w500).setColor(Colors.black),
          const Spacer(),
          Switch.adaptive(
            value: value,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.yellowFFD54F,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.grayE8E8E8,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Row(
        children: [
          Expanded(child: CMText.text(label).setSpSize(16).setWeight(.w500).setColor(Colors.black)),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grayC8C8C8, size: 22),
        ],
      ),
    ).setSize(height: 48).setOnTap(onTap);
  }
}

class _InputActionRow extends StatelessWidget {
  const _InputActionRow({required this.label, required this.controller, required this.action});

  final String label;
  final TextEditingController controller;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: CMText.text(label).setSpSize(16).setWeight(.w500).setColor(Colors.black),
          ),
          Expanded(
            child:
                CmWidget(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                              decoration: const AppInputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                          action,
                        ],
                      ),
                    )
                    .setSize(height: 40)
                    .setPadding(const EdgeInsets.only(left: 12, right: 4))
                    .setBackground(AppColors.grayF0F0F0)
                    .setRadius(20),
          ),
        ],
      ),
    );
  }
}

class _GreenCapsuleButton extends StatelessWidget {
  const _GreenCapsuleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmButton(
      CMText.text(label).setSpSize(13).setWeight(.w700),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      background: AppColors.green1CFF8A,
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
    );
  }
}

class _GreenCircleButton extends StatelessWidget {
  const _GreenCircleButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CmButton(
      CMText.text(label).setSpSize(13).setWeight(.w700),
      width: 40,
      height: 32,
      background: AppColors.green1CFF8A,
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
    );
  }
}

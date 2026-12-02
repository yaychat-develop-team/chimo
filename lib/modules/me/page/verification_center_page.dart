import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/app_jumper.dart';
import '../../../app/global_config.dart';
import '../../../app/session_info.dart';
import '../../../common/models/server_client/base.pbenum.dart';
import '../../../common/models/server_client/user.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../../common/widgets/settings_tile.dart';
import '../../../common/widgets/app_loading.dart';

/// 认证中心。对齐 joyride `AuthCenterPage`（不是直接开 gsVerifyUrl）。
class VerificationCenterPage extends StatefulWidget {
  const VerificationCenterPage({super.key});

  @override
  State<VerificationCenterPage> createState() => _VerificationCenterPageState();
}

class _VerificationCenterPageState extends State<VerificationCenterPage> {
  User? _user;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await SessionInfo.refreshUserInfo();
    if (!mounted) return;
    setState(() {
      _user = SessionInfo.currentUser;
      _loading = false;
    });
  }

  String _groupStatus(User user) {
    if (user.gsGroupId.toInt() > 0) return 'Joined';
    return switch (user.joinGroupStatus) {
      2 => 'Reviewing',
      3 => 'Rejected',
      4 => 'Joined',
      _ => 'Not applied',
    };
  }

  Future<void> _onGuestVerified() async {
    final user = _user;
    if (user == null || user.job != Job.BOSS) return;
    final url = GlobalConfig.confResp?.gsVerifyUrl.trim() ?? '';
    if (url.isEmpty) {
      AppToast.info('Coming soon');
      return;
    }
    await AppJumper.toWeb(url: url, title: 'Guest Verified');
    await _refresh();
  }

  Future<void> _onJoinGuild() async {
    final user = _user;
    if (user == null) return;
    if (user.gsGroupId.toInt() > 0) {
      AppToast.info('Already joined a guild');
      return;
    }
    final url = user.joinGroupUrl.trim();
    if (url.isEmpty) {
      AppToast.info('Coming soon');
      return;
    }
    await AppJumper.toWeb(url: url, title: 'Join Guild');
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final isBoss = user?.job == Job.BOSS;
    final showJoinGuild = user != null &&
        !isBoss &&
        (user.joinGroupUrl.trim().isNotEmpty || user.gsGroupId.toInt() > 0);

    return AppScaffold(
      appBar: const AppNavBar(title: 'Verification Center'),
      body: _loading
          ? const AppLoading()
          : ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 24.w),
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.black1C1C1E,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      SettingsTile(
                        title: 'Guest Verified',
                        subtitle: isBoss ? 'Unverified' : 'Verified',
                        onTap: _onGuestVerified,
                      ),
                      if (showJoinGuild) ...[
                        const Divider(height: 1, color: AppColors.black111111),
                        SettingsTile(
                          title: 'Join Guild',
                          subtitle: _groupStatus(user),
                          onTap: _onJoinGuild,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

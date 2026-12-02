import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/app_scaffold.dart';
import '../logic/account_security_logic.dart';
import '../../../common/widgets/settings_tile.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/widgets/app_loading.dart';

/// 账号安全入口（对齐 forya AccountSecurityPage）。
class AccountSecurityPage extends StatefulWidget {
  const AccountSecurityPage({super.key});

  @override
  State<AccountSecurityPage> createState() => _AccountSecurityPageState();
}

class _AccountSecurityPageState extends State<AccountSecurityPage> {
  late final AccountSecurityLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(AccountSecurityLogic());
  }

  @override
  void dispose() {
    Get.delete<AccountSecurityLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AppScaffold(
        appBar: AppNavBar(title: 'Account Security'),
        body: logic.loading.value
            ? const AppLoading()
            : ListView(
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.black1C1C1E,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: SettingsTile(title: 'Cancel Account', onTap: logic.openCancelAccount),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

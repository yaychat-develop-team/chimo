import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/models/server_client/merch/gacha.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/widgets/app_scaffold.dart';

/// 发布求购。对齐 joyride `BountyEditPage`。
class BountyEditPage extends StatefulWidget {
  const BountyEditPage({super.key});

  @override
  State<BountyEditPage> createState() => _BountyEditPageState();
}

class _BountyEditPageState extends State<BountyEditPage> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) {
      AppToast.info('Please enter content');
      return;
    }
    AppDialog.blockingProgress();
    final rsp = await ChimoApis.merch.publish(PublishWantListingReq(content: text));
    AppJumper.backIfPossible();
    if (rsp.ok) {
      AppToast.info('Published');
      Get.back(result: true);
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Failed' : rsp.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: const Color(0xFF0A0A14),
      appBar: AppNavBar(
        title: 'Post Bounty',
        titleStyle: const TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.w600),
        trailing: GestureDetector(
          onTap: _publish,
          child: Container(
            margin: EdgeInsets.only(right: 16.w),
            width: 60.w,
            height: 28.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.w),
              gradient: const LinearGradient(colors: [Color(0xFFFF41FF), Color(0xFF6922FF)]),
            ),
            child: Text(
              'Post',
              style: TextStyle(color: AppColors.white, fontSize: 12.sp, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: TextField(
          controller: _ctrl,
          focusNode: _focus,
          expands: true,
          maxLines: null,
          maxLength: 300,
          cursorColor: Colors.white,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14),
          decoration: const InputDecoration(
            border: InputBorder.none,
            hintText: 'Describe what you want to buy...',
            hintStyle: TextStyle(color: Colors.white30, fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

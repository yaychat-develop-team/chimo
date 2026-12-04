import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/app_jumper.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/cm_button.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../logic/profile_setup_logic.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 注册后资料完善：性别 + 生日（Figma 完善资料）。
///
/// 手机 OTP / 邮箱 / Apple 未完成资料时共用此流程，
/// 随后进入头像+昵称 → 欢迎 → 部落。
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  late final ProfileSetupLogic logic;

  @override
  void initState() {
    super.initState();
    logic = Get.put(ProfileSetupLogic());
  }

  @override
  void dispose() {
    Get.delete<ProfileSetupLogic>();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    var temp = logic.pickerInitial;
    final picked = await AppBottomSheet.show<DateTime>(
      backgroundColor: AppColors.black1C1C1E,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Builder(
        builder: (context) {
          return SafeArea(
            child: SizedBox(
              height: 320,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                    child: Row(
                      children: [
                        CmButton(
                          CMText.text(
                            'Cancel',
                          ).setSize(14).setWeight(.w500).setColor(AppColors.gray9A9A9A),
                          padding: const EdgeInsets.all(12),
                          onTap: () => AppJumper.back(),
                        ),
                        const Spacer(),
                        CmButton(
                          CMText.text(
                            'Done',
                          ).setSize(14).setWeight(.w600).setColor(AppColors.green00F875),
                          padding: const EdgeInsets.all(12),
                          onTap: () => AppJumper.back(result: temp),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoTheme(
                      data: const CupertinoThemeData(
                        brightness: Brightness.dark,
                        textTheme: CupertinoTextThemeData(
                          dateTimePickerTextStyle: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      ),
                      child: CupertinoDatePicker(
                        mode: CupertinoDatePickerMode.date,
                        initialDateTime: temp,
                        maximumDate: logic.birthdayCeiling,
                        minimumDate: ProfileSetupLogic.birthdayFloor,
                        onDateTimeChanged: (value) => temp = value,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (picked != null && mounted) logic.setBirthday(picked);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Obx(
      () => AppScaffold(
        backgroundColor: AppColors.black111111,
        appBar: AppNavBar(
          title: "Spice up your profile!",
          onBack: () => Get.back(),
          trailing: CmButton(
            CMText.text('Skip').setSize(14).setWeight(.w500).setColor(AppColors.gray9A9A9A),
            enabled: !logic.saving.value,
            onTap: logic.skip,
          ),
        ),
        body: Padding(
          padding: EdgeInsets.fromLTRB(30, 16, 30, 16 + bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CMText.text(
                'Spice up your profile!',
              ).setSize(26).setWeight(.w700).setHeight(1.5).setColor(Colors.white),
              36.vGap,
              CMText.text('Gender', style: CMText.label),
              12.vGap,
              Row(
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _GenderCard(
                        label: "I'm male",
                        selected: logic.gender.value == ProfileGender.male,
                        image: logic.gender.value == ProfileGender.male
                            ? AppAssets.genderMaleSelected
                            : AppAssets.genderMaleImg,
                        onTap: () => logic.selectGender(ProfileGender.male),
                      ),
                    ),
                  ),
                  18.hGap,
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _GenderCard(
                        label: "I'm female",
                        selected: logic.gender.value == ProfileGender.female,
                        image: logic.gender.value == ProfileGender.female
                            ? AppAssets.genderFemaleSelected
                            : AppAssets.genderFemaleImg,
                        onTap: () => logic.selectGender(ProfileGender.female),
                      ),
                    ),
                  ),
                ],
              ),
              36.vGap,
              CMText.text("When's your birthday?", style: CMText.label),
              12.vGap,
              CmWidget(
                    child: CMText.text(logic.birthdayLabel)
                        .setSize(14)
                        .setWeight(.w400)
                        .setColor(
                          logic.birthday.value == null ? AppColors.gray8A8A8A : Colors.white,
                        ),
                  )
                  .setSize(height: 54)
                  .setPadding(const EdgeInsets.symmetric(horizontal: 16))
                  .setAlignment(Alignment.centerLeft)
                  .setBackground(AppColors.black2A2A2A)
                  .setRadius(27)
                  .setOnTap(_pickBirthday),
              60.vGap,
              CmButton.primary
                  .setChild(CMText.button(logic.saving.value ? 'Saving…' : 'Next'))
                  .setWidth(134)
                  .setEnabled(logic.canNext)
                  .setOnTap(logic.canNext ? logic.next : null)
                  .center(),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.label,
    required this.image,
    required this.onTap,
    required this.selected,
  });

  final String label;
  final String image;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
      child: Stack(
        children: [
          Positioned.fill(child: Chimo.image(image, fit: BoxFit.contain)),
          Positioned(
            top: 6,
            left: 0,
            right: 0,
            child: CMText.text(label)
                .setSize(14)
                .setWeight(.w600)
                .setColor(selected ? AppColors.green00F875 : AppColors.grayB0B0B0)
                .setTextAlign(.center),
          ),
        ],
      ),
    ).setOnTap(onTap);
  }
}

import 'package:flutter/material.dart';

import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import 'room_barrage_host.dart';
import 'package:chimo/common/utils/chimo.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../../../common/theme/cm_widget.dart';

class RoomBarragePetBody extends StatelessWidget {
  const RoomBarragePetBody({super.key, required this.host});

  final RoomBarrageHost host;

  @override
  Widget build(BuildContext context) {
    final pet = host.message.pet;
    if (pet == null) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Chimo.image(pet.icon, width: 30, height: 30, fit: BoxFit.contain),
        8.hGap,
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: CMText.text(pet.name)
                        .setSpSize(11)
                        .setColor(AppColors.white70)
                        .setMaxLines(1)
                        .setOverflow(.ellipsis),
                  ),
                  6.hGap,
                  UnconstrainedBox(
                    child: CmWidget(
                      child: Container(
                        height: 16,
                        constraints: const BoxConstraints(maxWidth: 120),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: const ShapeDecoration(
                          shape: StadiumBorder(),
                          color: AppColors.yellow29FDF652,
                        ),
                        child: CMText.text(pet.tag)
                            .setSpSize(11)
                            .setColor(AppColors.green29EEAA)
                            .setMaxLines(1)
                            .setOverflow(.ellipsis),
                      ),
                    ).setOnTap(() => host.openProfile(uid: pet.ownerUid, name: pet.tag)),
                  ),
                ],
              ),
              4.vGap,
              Container(
                constraints: const BoxConstraints(maxWidth: 213),
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.black30,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: CMText.text(pet.text).setSpSize(12).setWeight(.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

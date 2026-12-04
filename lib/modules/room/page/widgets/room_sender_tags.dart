import 'package:flutter/material.dart';

import '../../../../common/constants/app_assets.dart';
import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../model/room_message.dart';
import 'package:chimo/common/utils/chimo.dart';
import '../../../../common/theme/cm_widget.dart';

/// 座驾小图和昵称之间的身份标。
class RoomSenderTagsView extends StatelessWidget {
  const RoomSenderTagsView({
    super.key,
    required this.tags,
    required this.name,
    this.carIcon = '',
    this.onNameTap,
  });

  final RoomSenderTags tags;
  final String name;
  final String carIcon;
  final VoidCallback? onNameTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (!tags.secret && carIcon.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Chimo.image(carIcon, width: 24, height: 14, fit: BoxFit.fill),
          ),
        if (!tags.secret) ...[
          _gender(tags.gender),
          if (tags.heartie) _heartie(),
          _icon(tags.novaIcon),
          _icon(tags.vipIcon),
          _chip(tags.carLevel),
          _icon(tags.knightIcon),
          _chip(tags.jobLabel),
          if (tags.robot) _chip('Bot'),
          _chip(tags.newer),
          ...tags.tagIcons.map(_icon),
          _relation(),
        ],
        _name(),
      ],
    );
  }

  Widget _gender(String gender) {
    final value = gender.trim().toLowerCase();
    if (value.isEmpty) return const SizedBox.shrink();
    final male = value == 'male';
    return Padding(
      padding: const EdgeInsets.only(right: 4, top: 3, bottom: 3),
      child: Chimo.image(male ? AppAssets.roomMale : AppAssets.roomFemale, width: 16, height: 16),
    );
  }

  Widget _heartie() {
    return UnconstrainedBox(
      child: Container(
        height: 18,
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          gradient: AppColors.auctionActorScore,
        ),
        child: CMText.text('Heartie').setSpSize(10).setWeight(.w700),
      ),
    );
  }

  Widget _icon(String url) {
    final src = url.trim();
    if (src.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Chimo.image(src, height: 22, fit: BoxFit.fitHeight),
    );
  }

  Widget _chip(String label) {
    final text = label.trim();
    if (text.isEmpty) return const SizedBox.shrink();
    return UnconstrainedBox(
      child: CmWidget(child: CMText.text(text).setSpSize(10).setWeight(.w600))
          .setSize(height: 22)
          .setMargin(const EdgeInsets.only(right: 4))
          .setPadding(const EdgeInsets.symmetric(horizontal: 6))
          .setAlignment(Alignment.center)
          .setBackground(AppColors.white20)
          .setRadius(4),
    );
  }

  Widget _relation() {
    final src = tags.relationIcon.trim();
    if (src.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: SizedBox(
        height: 22,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Chimo.image(src, height: 22, fit: BoxFit.fitHeight),
            if (tags.relationName.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(left: tags.relationInset.toDouble()),
                child: SizedBox(
                  width: 30,
                  child: CMText.text(
                    tags.relationName,
                  ).setSpSize(10).setWeight(.w500).setMaxLines(1).setOverflow(.ellipsis),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _name() {
    final label = name.trim();
    if (label.isEmpty) return const SizedBox.shrink();
    final style = TextStyle(
      color: AppColors.white,
      fontSize: 12,
      height: 1.2,
      fontWeight: tags.nameColors.isEmpty ? FontWeight.w400 : FontWeight.w500,
    );
    final text = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 80),
      child: CMText.text(label, style: style).setMaxLines(1).setOverflow(TextOverflow.ellipsis),
    );
    final colors = tags.nameColors.map(_parseColor).whereType<Color>().toList();
    Widget child;
    if (colors.isEmpty) {
      child = text;
    } else if (colors.length == 1) {
      child = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 80),
        child: CMText.text(
          label,
          style: style.copyWith(color: colors.first),
        ).setMaxLines(1).setOverflow(TextOverflow.ellipsis),
      );
    } else {
      child = ShaderMask(
        shaderCallback: (bounds) {
          return LinearGradient(colors: colors).createShader(bounds);
        },
        blendMode: BlendMode.srcIn,
        child: text,
      );
    }
    if (onNameTap == null) return child;
    return CmWidget(child: child).setOnTap(onNameTap);
  }

  Color? _parseColor(String raw) {
    var hex = raw.trim();
    if (hex.startsWith('#')) hex = hex.substring(1);
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return null;
    final value = int.tryParse(hex, radix: 16);
    if (value == null) return null;
    return Color(value);
  }
}

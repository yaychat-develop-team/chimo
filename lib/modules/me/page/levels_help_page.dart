import 'package:flutter/material.dart';

import '../../../common/theme/cm_text.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 等级常见问题。
class LevelsHelpPage extends StatelessWidget {
  const LevelsHelpPage({super.key});

  static const _faqs = [
    (
      question: '1. What is the level?',
      answer:
          "The level is a symbol of the user's wealth and contribution in the platform, the more Joy Coins spent on the platform, the higher the level.",
    ),
    (
      question: '2. How to upgrade the level?',
      answer:
          'Joy Coins can be spent on the platform to earn experience points, every 1 Joy Coins spent will earn 1 experience point, once the experience point reaches the specified number, the level will be upgraded automatically.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(title: 'Level Introduction'),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _faqs.length,
        separatorBuilder: (_, _) => 22.vGap,
        itemBuilder: (context, index) {
          final faq = _faqs[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CMText.text(faq.question, style: CMText.darkTitle.copyWith(height: 1.35)),
              8.vGap,
              CMText.text(faq.answer).setSpSize(14).setWeight(.w400).setHeight(1.45),
            ],
          );
        },
      ),
    );
  }
}

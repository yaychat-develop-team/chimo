import 'package:flutter/material.dart';

import '../../../common/theme/cm_text.dart';
import '../../../common/widgets/app_scaffold.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Joy Coins 充值常见问题。
class CoinsHelpPage extends StatelessWidget {
  const CoinsHelpPage({super.key});

  static const _faqs = [
    (
      question: '1.What are Joy Coins?',
      answer: 'Joy Coins is a virtual currency in Chimo that can be obtained by recharging.',
    ),
    (
      question: '2.Where can Joy Coins be used?',
      answer: 'Joy Coins can only be used within the platform.',
    ),
    (
      question: '3.What should I pay attention to when recharging Joy Coins?',
      answer:
          'Joy Coins is non-refundable and cannot be withdrawn after recharging. Please confirm that everything is correct before proceeding with the recharge.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppNavBar(title: 'Chimo'),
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
              CMText.text(faq.answer, style: CMText.body.copyWith(height: 1.45)),
            ],
          );
        },
      ),
    );
  }
}

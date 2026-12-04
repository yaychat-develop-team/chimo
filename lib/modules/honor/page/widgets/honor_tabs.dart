import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../common/theme/app_colors.dart';
import '../../../../common/theme/cm_text.dart';
import '../../../../common/theme/cm_widget.dart';

/// 荣誉页双 Tab：等分居中 + 短绿色下划线（对齐设计稿）。
class HonorTabs extends StatelessWidget {
  const HonorTabs({
    super.key,
    required this.index,
    required this.onSelected,
    this.labels = const ['Received', 'Attainable'],
  });

  final int index;
  final ValueChanged<int> onSelected;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return CmWidget(
          child: Row(
            children: List.generate(labels.length, (i) {
              final selected = i == index;
              return Expanded(
                child: CmWidget(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Center(
                          child: CMText.text(labels[i])
                              .setSpSize(15)
                              .setWeight(selected ? FontWeight.w600 : FontWeight.w500)
                              .setColor(selected ? AppColors.white : AppColors.gray9A9A9A)
                              .setHeight(1.2)
                              .setTextAlign(.center),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        height: 2,
                        width: selected ? 28 : 0,
                        decoration: BoxDecoration(
                          color: AppColors.green00FEA8,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ).setOnTap(() => onSelected(i)),
              );
            }),
          ),
        )
        .setSize(height: 44)
        .setPadding(EdgeInsets.symmetric(horizontal: 20.w))
        .setAlignment(Alignment.center)
        .setBorder(Border(bottom: BorderSide(color: AppColors.white10)));
  }
}

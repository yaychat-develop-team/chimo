import 'package:flutter/material.dart';

/// 页面加载中占位：居中的圆形进度条，颜色跟随主题（见 [AppTheme] 的 progressIndicatorTheme）。
class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(strokeWidth: 2));
  }
}

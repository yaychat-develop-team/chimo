import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

/// 自定义按钮组件，child自己定义。
class CmButton extends StatelessWidget {
  final Widget? child;

  final double? width;
  final double? height;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  final Color? background;
  final Gradient? gradient;

  final BorderRadiusGeometry? borderRadius;
  final Border? border;
  final List<BoxShadow>? shadows;

  final AlignmentGeometry alignment;
  final Clip clipBehavior;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  final bool enabled;
  final double opacity;

  final Duration duration;
  final Curve curve;

  final HitTestBehavior behavior;

  const CmButton(
    this.child, {
    super.key,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.background,
    this.gradient,
    this.borderRadius,
    this.border,
    this.shadows,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.opacity = 1,
    this.duration = Duration.zero,
    this.curve = Curves.linear,
    this.behavior = HitTestBehavior.opaque,
  });

  CmButton _copy({
    Widget? child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    Color? background,
    Gradient? gradient,
    BorderRadiusGeometry? borderRadius,
    Border? border,
    List<BoxShadow>? shadows,
    AlignmentGeometry? alignment,
    Clip? clipBehavior,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    bool? enabled,
    double? opacity,
    Duration? duration,
    Curve? curve,
    HitTestBehavior? behavior,
  }) {
    return CmButton(
      child ?? this.child,
      key: key,
      width: width ?? this.width,
      height: height ?? this.height,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      background: background ?? this.background,
      gradient: gradient ?? this.gradient,
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      shadows: shadows ?? this.shadows,
      alignment: alignment ?? this.alignment,
      clipBehavior: clipBehavior ?? this.clipBehavior,
      onTap: onTap ?? this.onTap,
      onLongPress: onLongPress ?? this.onLongPress,
      enabled: enabled ?? this.enabled,
      opacity: opacity ?? this.opacity,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      behavior: behavior ?? this.behavior,
    );
  }

  static CmButton get primary =>
      CmButton(null).setGradient(AppColors.primaryGradient).setHeight(54).setRadius(27);

  static CmButton get grident =>
      CmButton(null).setGradient(AppColors.primaryGradient).setHeight(48).setRadius(24);

  /// 子组件
  CmButton setChild(Widget value) => _copy(child: value);

  /// 宽度
  CmButton setWidth(double value) => _copy(width: value);

  /// 高度
  CmButton setHeight(double value) => _copy(height: value);

  /// 宽高
  CmButton setSize({double? width, double? height}) => _copy(width: width, height: height);

  /// 内边距
  CmButton setPadding(EdgeInsetsGeometry value) => _copy(padding: value);

  /// 外边距
  CmButton setMargin(EdgeInsetsGeometry value) => _copy(margin: value);

  /// 背景颜色
  CmButton setBackground(Color value) => _copy(background: value, gradient: null);

  /// 渐变背景
  CmButton setGradient(Gradient value) => _copy(gradient: value, background: null);

  /// 圆角
  CmButton setRadius(double value) => _copy(borderRadius: BorderRadius.circular(value));

  /// 自定义圆角
  CmButton setBorderRadius(BorderRadiusGeometry value) => _copy(borderRadius: value);

  /// 边框
  CmButton setBorder(Border value) => _copy(border: value);

  /// 阴影
  CmButton setShadow(List<BoxShadow> value) => _copy(shadows: value);

  /// 单个阴影
  CmButton setBoxShadow(BoxShadow value) => _copy(shadows: [value]);

  /// 对齐
  CmButton setAlignment(AlignmentGeometry value) => _copy(alignment: value);

  /// 裁剪方式
  CmButton setClipBehavior(Clip value) => _copy(clipBehavior: value);

  /// 点击事件
  CmButton setOnTap(VoidCallback? value) => _copy(onTap: value);

  /// 长按事件
  CmButton setOnLongPress(VoidCallback? value) => _copy(onLongPress: value);

  /// 是否启用
  CmButton setEnabled(bool value) => _copy(enabled: value);

  /// 透明度
  CmButton setOpacity(double value) => _copy(opacity: value.clamp(0.0, 1.0));

  /// 动画时长
  CmButton setDuration(Duration value) => _copy(duration: value);

  /// 动画曲线
  CmButton setCurve(Curve value) => _copy(curve: value);

  /// 点击区域行为
  CmButton setHitTestBehavior(HitTestBehavior value) => _copy(behavior: value);

  @override
  Widget build(BuildContext context) {
    final active = enabled && (onTap != null || onLongPress != null);

    return AnimatedOpacity(
      duration: duration,
      curve: curve,
      opacity: enabled ? opacity : opacity * 0.5,
      child: GestureDetector(
        behavior: behavior,
        onTap: active ? onTap : null,
        onLongPress: active ? onLongPress : null,
        child: Container(
          width: width?.w,
          height: height?.w,
          padding: padding,
          margin: margin,
          alignment: alignment,
          clipBehavior: clipBehavior,
          decoration: BoxDecoration(
            color: gradient == null ? background : null,
            gradient: gradient,
            borderRadius: borderRadius,
            border: border,
            boxShadow: shadows,
          ),
          child: child,
        ),
      ),
    );
  }
}

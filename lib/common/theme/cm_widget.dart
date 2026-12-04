import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 通用包装组件，设置属性，最后统一 build。
class CmWidget extends StatelessWidget {
  const CmWidget({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.alignment,
    this.background,
    this.gradient,
    this.borderRadius,
    this.border,
    this.boxShadow,
    this.onTap,
  });

  final Widget? child;

  final double? width;
  final double? height;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;

  final Color? background;
  final Gradient? gradient;
  final BorderRadiusGeometry? borderRadius;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  CmWidget _copy({
    Widget? child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    AlignmentGeometry? alignment,
    Color? background,
    Gradient? gradient,
    BorderRadiusGeometry? borderRadius,
    Border? border,
    List<BoxShadow>? boxShadow,
    VoidCallback? onTap,
  }) {
    return CmWidget(
      key: key,
      width: width ?? this.width,
      height: height ?? this.height,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      alignment: alignment ?? this.alignment,
      background: background ?? this.background,
      gradient: gradient ?? this.gradient,
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      boxShadow: boxShadow ?? this.boxShadow,
      onTap: onTap ?? this.onTap,
      child: child ?? this.child,
    );
  }

  /// 子组件
  CmWidget setChild(Widget value) => _copy(child: value);

  /// 宽高
  CmWidget setSize({double? width, double? height}) => _copy(width: width, height: height);

  /// 内边距
  CmWidget setPadding(EdgeInsetsGeometry? value) => _copy(padding: value);

  /// 外边距
  CmWidget setMargin(EdgeInsetsGeometry? value) => _copy(margin: value);

  /// 对齐，设置后子组件按对齐方式放置。
  CmWidget setAlignment(AlignmentGeometry? value) => _copy(alignment: value);

  /// 背景颜色
  CmWidget setBackground(Color? value) => _copy(background: value);

  /// 渐变色
  CmWidget setGradient(Gradient? value) => _copy(gradient: value);

  /// 圆角，超出圆角的子组件会被裁剪。
  CmWidget setRadius(double value) => _copy(borderRadius: BorderRadius.circular(value.r));

  /// 边框
  CmWidget setBorder(Border value) => _copy(border: value);

  /// 阴影
  CmWidget setBoxShadow(List<BoxShadow>? value) => _copy(boxShadow: value);

  /// 普通点击事件。
  CmWidget setOnTap(VoidCallback? value) => _copy(onTap: value);

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: width?.w,
      height: height?.w,
      padding: padding,
      margin: margin,
      alignment: alignment,
      clipBehavior: borderRadius != null ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: background,
        gradient: gradient,
        boxShadow: boxShadow,
        borderRadius: borderRadius,
        border: border,
      ),
      child: child,
    );
    if (onTap != null) {
      return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: content);
    }
    return content;
  }
}

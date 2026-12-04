import 'package:chimo/common/utils/cm_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 通用包装组件，参考 [CmButton] 的写法：链式 `setXxx()` 设置属性，最后统一 build。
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
    this.borderRadius,
    this.border,
    this.opacity = 1,
    this.ignoring = false,
    this.onTap,
  });

  final Widget? child;

  final double? width;
  final double? height;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final AlignmentGeometry? alignment;

  final Color? background;
  final BorderRadiusGeometry? borderRadius;
  final Border? border;

  final double opacity;
  final bool ignoring;
  final VoidCallback? onTap;

  CmWidget _copy({
    Widget? child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    AlignmentGeometry? alignment,
    Color? background,
    BorderRadiusGeometry? borderRadius,
    Border? border,
    double? opacity,
    bool? ignoring,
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
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      opacity: opacity ?? this.opacity,
      ignoring: ignoring ?? this.ignoring,
      onTap: onTap ?? this.onTap,
      child: child ?? this.child,
    );
  }

  /// 子组件
  CmWidget setChild(Widget value) => _copy(child: value);

  /// 宽高
  CmWidget setSize({double? width, double? height}) => _copy(width: width, height: height);

  /// 内边距
  CmWidget setPadding(EdgeInsetsGeometry value) => _copy(padding: value);

  /// 外边距
  CmWidget setMargin(EdgeInsetsGeometry value) => _copy(margin: value);

  /// 对齐，设置后子组件按对齐方式放置。
  CmWidget setAlignment(AlignmentGeometry value) => _copy(alignment: value);

  /// 背景颜色
  CmWidget setBackground(Color value) => _copy(background: value);

  /// 圆角，超出圆角的子组件会被裁剪。
  CmWidget setRadius(double value) => _copy(borderRadius: BorderRadius.circular(value.r));

  /// 边框
  CmWidget setBorder(Border value) => _copy(border: value);

  /// 透明度
  CmWidget setOpacity(double value) => _copy(opacity: value.clamp(0.0, 1.0));

  /// 是否忽略点击
  CmWidget setIgnoring(bool value) => _copy(ignoring: value);

  /// 普通点击事件，不会被节流。
  CmWidget setOnTap(VoidCallback? value) => _copy(onTap: value);

  /// 节流点击事件，同一间隔内只执行第一次。
  CmWidget onThrottleTap(
    VoidCallback value, {
    String tag = 'default',
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return _copy(
      onTap: () => CmUtils.throttle(value, tag: tag, duration: duration),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: width?.w,
      height: height?.w,
      padding: padding,
      margin: margin,
      alignment: alignment,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: background, borderRadius: borderRadius, border: border),
      child: child,
    );
    if (onTap != null) {
      content = GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: content);
    }
    return Opacity(
      opacity: opacity,
      child: IgnorePointer(ignoring: ignoring, child: content),
    );
  }
}

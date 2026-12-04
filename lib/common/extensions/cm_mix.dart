import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension WidgetExt on Widget {
  /// 设置宽高，要在CmWidget最后调用。避免中断链式调用。
  Widget sized({double? width, double? height}) => SizedBox(width: width?.w, height: height?.w);

  /// 设置圆角，要在CmWidget最后调用。避免中断链式调用。
  Widget radius(double value) =>
      ClipRRect(borderRadius: BorderRadius.circular(value.r), child: this);

  /// 设置圆形，要在CmWidget最后调用。避免中断链式调用。
  Widget circled() => ClipOval(child: this);

  /// 设置弹性布局，要在CmWidget最后调用。避免中断链式调用。
  Widget expanded([int flex = 1]) => Expanded(flex: flex, child: this);

  /// 设置弹性布局，要在CmWidget最后调用。避免中断链式调用。
  Widget flex([int flex = 1]) => Flexible(flex: flex, child: this);

  /// 设置对齐方式，要在CmWidget最后调用。避免中断链式调用。
  Widget align([Alignment alignment = Alignment.center]) =>
      Align(alignment: alignment, child: this);

  /// 设置居中，要在CmWidget最后调用。避免中断链式调用。
  Widget centered() => Center(child: this);

  /// 设置透明度，要在CmWidget最后调用。避免中断链式调用。
  Widget opacity(double value) => Opacity(opacity: value.clamp(0.0, 1.0), child: this);

  /// 设置点击事件
  Widget onTap(VoidCallback? value) =>
      GestureDetector(onTap: value, behavior: HitTestBehavior.opaque, child: this);

  // /// 设置外边距
  // Widget margin([EdgeInsetsGeometry margin = const EdgeInsets.all(16)]) =>
  //     Padding(padding: margin, child: this);

  // /// 设置内边距
  // Widget padding([EdgeInsetsGeometry padding = const EdgeInsets.all(16)]) =>
  //     Padding(padding: padding, child: this);

  // /// 设置背景颜色
  // Widget background([Color color = Colors.white]) => ColoredBox(color: color, child: this);

  // /// 设置渐变色
  // Widget gradient([Gradient gradient = const LinearGradient(colors: [Colors.white, Colors.black])]) => DecoratedBox(decoration: BoxDecoration(gradient: gradient), child: this);
}

extension NumExt on num {
  /// 垂直间距
  SizedBox get vGap => SizedBox(height: toDouble().w);

  /// 水平间距
  SizedBox get hGap => SizedBox(width: toDouble().w);

  /// 宽高
  SizedBox get squareBox => SizedBox(width: toDouble().w, height: toDouble().w);

  /// 圆角
  BorderRadius get radius => BorderRadius.circular(toDouble().r);
}

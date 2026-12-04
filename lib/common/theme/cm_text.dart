import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';

extension CMTextStyle on TextStyle {
  TextStyle setSize(double value) => copyWith(fontSize: value.sp);
  TextStyle setWeight(FontWeight value) => copyWith(fontWeight: value);
  TextStyle setColor(Color value) => copyWith(color: value);
  TextStyle setHeight(double value) => copyWith(height: value);
  TextStyle setLetterSpacing(double value) => copyWith(letterSpacing: value);
  TextStyle setFamily(String value) => copyWith(fontFamily: value);
  TextStyle setShadows(List<Shadow> value) => copyWith(shadows: value);
  TextStyle setForeground(Paint value) => copyWith(foreground: value);
  TextStyle setLocale(Locale value) => copyWith(locale: value);
  TextStyle setOverflow(TextOverflow value) => copyWith(overflow: value);
}

/// 常用文字样式与入口。`CMText.text('Hi')` 返回的是 [Text]，可继续接 `.setXxx()` 链式设置。
/// 链式设置 [Text] 属性，每个方法都返回新的 [Text]。
/// color 和 foreground 只能设置一个，同时设置会报错。
extension CMText on Text {
  /// 区块标题、人名。
  static final darkTitle = TextStyle(
    color: AppColors.black111111,
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
  );

  static final buttonTitle = TextStyle(
    color: AppColors.black111111,
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
  );

  /// 次要正文。
  static final body = TextStyle(
    color: AppColors.gray9A9A9A,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
  );

  /// 表单标签、列表项标题。
  static final label = TextStyle(
    color: AppColors.white,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
  );

  /// 输入框里的文字。
  static final field = TextStyle(
    color: AppColors.white,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
  );

  static Text text(String text, {Key? key, TextStyle? style}) => Text(text, key: key, style: style);

  /// 按钮文字。
  static Text button(String text) => Text(text, style: buttonTitle);

  /// 统一复制 Text 属性
  Text copyWith({
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    bool? softWrap,
    TextDirection? textDirection,
  }) {
    final span = textSpan;

    if (span != null) {
      return Text.rich(
        span,
        key: key,
        style: style ?? this.style,
        strutStyle: strutStyle,
        textAlign: textAlign ?? this.textAlign,
        textDirection: textDirection ?? this.textDirection,
        locale: locale,
        softWrap: softWrap ?? this.softWrap,
        overflow: overflow ?? this.overflow,
        textScaler: textScaler,
        maxLines: maxLines ?? this.maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
      );
    }

    return Text(
      data ?? '',
      key: key,
      style: style ?? this.style,
      strutStyle: strutStyle,
      textAlign: textAlign ?? this.textAlign,
      textDirection: textDirection ?? this.textDirection,
      locale: locale,
      softWrap: softWrap ?? this.softWrap,
      overflow: overflow ?? this.overflow,
      textScaler: textScaler,
      maxLines: maxLines ?? this.maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
    );
  }

  /// 字体颜色
  Text setColor(Color color) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(color: color));
  }

  /// 字体大小，原始像素值。
  Text setSize(double size) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(fontSize: size));
  }

  /// 字体大小，按设计稿自动 `.sp` 适配。
  Text setSpSize(double size) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(fontSize: size.sp));
  }

  /// 字体粗细
  Text setWeight(FontWeight weight) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(fontWeight: weight));
  }

  /// 粗体
  Text setBold() => setWeight(FontWeight.bold);

  /// 字体样式
  Text setStyle(TextStyle value) {
    return copyWith(style: (style ?? const TextStyle()).merge(value));
  }

  /// 行高
  Text setHeight(double value) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(height: value));
  }

  /// 字间距
  Text setLetterSpacing(double value) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(letterSpacing: value));
  }

  /// 斜体等字形
  Text setFontStyle(FontStyle value) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(fontStyle: value));
  }

  /// 字体
  Text setFontFamily(String value) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(fontFamily: value));
  }

  /// 阴影
  Text setShadows(List<Shadow> value) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(shadows: value));
  }

  /// 前景画笔，例如渐变文字。
  Text setForeground(Paint value) {
    return copyWith(style: (style ?? const TextStyle()).copyWith(foreground: value));
  }

  /// 对齐方式
  Text setTextAlign(TextAlign value) {
    return copyWith(textAlign: value);
  }

  /// 最大行数
  Text setMaxLines(int value) {
    return copyWith(maxLines: value);
  }

  /// 溢出方式
  Text setOverflow(TextOverflow value) {
    return copyWith(overflow: value);
  }

  /// 是否允许换行
  Text setSoftWrap(bool value) {
    return copyWith(softWrap: value);
  }

  /// 下划线
  Text setUnderline({Color? color, double? thickness}) {
    return copyWith(
      style: (style ?? const TextStyle()).copyWith(
        decoration: TextDecoration.underline,
        decorationColor: color,
        decorationThickness: thickness,
      ),
    );
  }

  /// 删除线
  Text setLineThrough() {
    return copyWith(
      style: (style ?? const TextStyle()).copyWith(decoration: TextDecoration.lineThrough),
    );
  }
}

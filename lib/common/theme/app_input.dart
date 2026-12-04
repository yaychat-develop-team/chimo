import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 无边框输入框。提示色和内边距仍由调用方传入，避免把搜索框和表单刷成同一种字。
class AppInputDecoration extends InputDecoration {
  const AppInputDecoration({
    super.hintText,
    super.hintStyle,
    super.isDense,
    super.isCollapsed,
    super.counterText,
    super.contentPadding,
  }) : super(border: InputBorder.none);
}

class CmInputText extends StatefulWidget {
  const CmInputText({
    super.key,
    this.leadingText,
    this.leading,
    this.height = 44,
    this.borderColor = const Color(0xFFFAFAFA),
    this.backgroundColor = const Color(0xFFFAFAFA),
    this.onLeadingTap,
    this.onRightTap,
    this.initialValue,
    this.onTextChanged,
    this.leftTitleStyle,
    this.hintText,
    this.hintStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: Color(0xFFD5D5D5),
    ),
    this.textStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Color(0xFF333333),
    ),
    this.keyboardType,
    this.inputFormatters,
    this.divider = true,
    this.readOnly = false,
    this.showDelete = true,
    this.readOnlyText,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.leftPadding = 15,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.textAlign = TextAlign.start,
    this.cursorColor,
    this.padding = EdgeInsets.zero,
  });

  final double height;
  final String? leadingText;
  final Widget? leading;

  final Color borderColor;
  final Color backgroundColor;

  final VoidCallback? onLeadingTap;
  final VoidCallback? onRightTap;

  final String? initialValue;
  final ValueChanged<String>? onTextChanged;

  final String? hintText;
  final TextStyle? leftTitleStyle;
  final TextStyle? hintStyle;
  final TextStyle? textStyle;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  final bool divider;
  final bool readOnly;
  final bool showDelete;

  final String? readOnlyText;

  final BorderRadius borderRadius;
  final double leftPadding;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final TextAlign textAlign;
  final Color? cursorColor;
  final EdgeInsetsGeometry padding;

  @override
  State<CmInputText> createState() => CmInputTextState();
}

class CmInputTextState extends State<CmInputText> {
  late TextEditingController _controller;
  late bool _ownController;

  bool _isDelVisible = false;

  @override
  void initState() {
    super.initState();

    _initController();
    _controller.addListener(_handleTextChanged);
    _updateDeleteVisibility();
  }

  @override
  void didUpdateWidget(covariant CmInputText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleTextChanged);

      if (_ownController) {
        _controller.dispose();
      }

      _initController();
      _controller.addListener(_handleTextChanged);
    }

    if (oldWidget.initialValue != widget.initialValue ||
        oldWidget.readOnlyText != widget.readOnlyText ||
        oldWidget.readOnly != widget.readOnly) {
      _syncText();
    }

    _updateDeleteVisibility();
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);

    if (_ownController) {
      _controller.dispose();
    }

    super.dispose();
  }

  void _initController() {
    _ownController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue ?? '');

    _syncText();
  }

  void _syncText() {
    final value = widget.readOnly && widget.readOnlyText != null
        ? widget.readOnlyText!
        : widget.initialValue;

    if (value != null && _controller.text != value) {
      _controller.text = value;
    }
  }

  /// 外部设置文本
  void setText(String value) {
    _controller.text = value;
  }

  /// 当前文本
  String get text => _controller.text;

  void _handleTextChanged() {
    _updateDeleteVisibility();
  }

  void _updateDeleteVisibility() {
    final visible = widget.showDelete && !widget.readOnly && _controller.text.isNotEmpty;

    if (_isDelVisible != visible && mounted) {
      setState(() => _isDelVisible = visible);
    }
  }

  void _onTextChanged(String value) {
    widget.onTextChanged?.call(value);
  }

  void _onDeleteClick() {
    _controller.clear();
    widget.onTextChanged?.call('');
  }

  Widget _buildDivider() {
    if (!widget.divider) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Container(width: 1, height: 30, color: const Color(0xffD5D5D5).withValues(alpha: 0.5)),
    );
  }

  Widget _buildLeadingWidget() {
    return GestureDetector(
      onTap: widget.onLeadingTap,
      child:
          widget.leading ??
          Text(
            widget.leadingText ?? '',
            style:
                widget.leftTitleStyle ??
                const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xff999999),
                ),
          ),
    );
  }

  Widget _buildDelete() {
    if (!_isDelVisible) return const SizedBox.shrink();

    return GestureDetector(
      onTap: _onDeleteClick,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 35,
        height: widget.height,
        child: Center(child: Image.asset('assets/images/ic_del.png', width: 16, height: 16)),
      ),
    );
  }

  List<TextInputFormatter> _getInputFormatters() {
    final keyboardType = widget.keyboardType;

    return [
      if (keyboardType == TextInputType.phone) ...[
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(11),
      ],
      if (keyboardType == TextInputType.number)
        TextInputFormatter.withFunction((oldValue, newValue) {
          final valid = RegExp(r'^\d*\.?\d*$').hasMatch(newValue.text);
          return valid ? newValue : oldValue;
        }),
      ...?widget.inputFormatters,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      padding: widget.padding,
      decoration: BoxDecoration(
        border: Border.all(color: widget.borderColor),
        color: widget.backgroundColor,
        borderRadius: widget.borderRadius,
      ),
      child: Row(
        children: [
          _buildLeadingWidget(),
          _buildDivider(),
          Expanded(
            child: TextFormField(
              controller: _controller,
              focusNode: widget.focusNode,
              enabled: widget.enabled,
              textAlign: widget.textAlign,
              cursorColor: widget.cursorColor,
              readOnly: widget.readOnly,
              onTap: widget.onRightTap,
              onChanged: _onTextChanged,
              keyboardType: widget.keyboardType,
              inputFormatters: _getInputFormatters(),
              style: widget.textStyle,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: widget.hintText,
                hintStyle: widget.hintStyle,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          _buildDelete(),
        ],
      ),
    );
  }
}

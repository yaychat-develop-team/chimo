import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/widgets/app_image.dart';
import 'package:chimo/common/extensions/cm_mix.dart';
import '../../../common/theme/cm_widget.dart';

/// 数量加减输入。对齐 joyride `CountInputWidget`。
class CountInputWidget extends StatefulWidget {
  const CountInputWidget({
    super.key,
    required this.minCount,
    required this.maxCount,
    required this.itemH,
    required this.valueChanged,
    this.defValue = 1,
  });

  final int minCount;
  final int maxCount;
  final double itemH;
  final ValueChanged<int> valueChanged;
  final int defValue;

  @override
  State<CountInputWidget> createState() => _CountInputWidgetState();
}

class _CountInputWidgetState extends State<CountInputWidget> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.defValue}');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(_ctrl.text) ?? widget.minCount;

  void _set(int value) {
    _ctrl.text = '$value';
    widget.valueChanged(value);
  }

  void _reduce() {
    final value = _value;
    if (value > widget.minCount) {
      _set(value - 1);
    } else {
      AppToast.info('Minimum is ${widget.minCount}');
    }
  }

  void _plus() {
    final value = _value;
    if (value < widget.maxCount) {
      _set(value + 1);
    } else {
      AppToast.info('Maximum is ${widget.maxCount}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.itemH,
      child: Row(
        children: [
          CmWidget(
            child: AppImage.image(
              AppAssets.marketReduce,
              width: widget.itemH,
              height: widget.itemH,
            ),
          ).setOnTap(_reduce),
          6.hGap,
          Expanded(
            child:
                CmWidget(
                      child: TextField(
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                        keyboardType: TextInputType.number,
                        controller: _ctrl,
                        cursorColor: Colors.white,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (v) {
                          final n = int.tryParse(v) ?? widget.minCount;
                          final clamped = n.clamp(widget.minCount, widget.maxCount);
                          if (clamped != n) _ctrl.text = '$clamped';
                          widget.valueChanged(clamped);
                        },
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.only(bottom: 0),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    )
                    .setAlignment(Alignment.center)
                    .setBorder(Border.all(color: Colors.white24))
                    .setRadius(widget.itemH / 2),
          ),
          6.hGap,
          CmWidget(
            child: AppImage.image(AppAssets.marketPlus, width: widget.itemH, height: widget.itemH),
          ).setOnTap(_plus),
        ],
      ),
    );
  }
}

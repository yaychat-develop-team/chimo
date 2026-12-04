import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_bottom_sheet.dart';
import '../../../common/theme/cm_text.dart';
import '../../../common/theme/cm_widget.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_empty_holder.dart';
import '../../../common/widgets/app_image.dart';
import 'goods_setting_sheet.dart';
import 'market_sheet_frame.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// 选择待售 / 回收物品。对齐 joyride `MineGoodsPage`。
class MineGoodsSheet extends StatefulWidget {
  const MineGoodsSheet({super.key, this.sell = true, this.selectedInfos, this.rate});

  final bool sell;
  final List<ItemInfo>? selectedInfos;
  final int? rate;

  static Future<T?> show<T>({bool sell = true, List<ItemInfo>? selectedInfos, int? rate}) {
    return AppBottomSheet.show<T>(
      isScrollControlled: true,
      child: MineGoodsSheet(sell: sell, selectedInfos: selectedInfos, rate: rate),
    );
  }

  @override
  State<MineGoodsSheet> createState() => _MineGoodsSheetState();
}

class _MineGoodsSheetState extends State<MineGoodsSheet> {
  final _datas = <ItemInfo>[];
  ItemInfo? _selectItem;

  String _uid(ItemInfo item) => '${item.id}_${item.period}_${item.type.name}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final selected = widget.selectedInfos?.map(_uid).toSet() ?? {};
    final rsp = await ChimoApis.merch.listUnused();
    if (rsp.ok && rsp.data != null) {
      _datas
        ..clear()
        ..addAll(rsp.data!.items.where((e) => !selected.contains(_uid(e))));
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        MarketSheetFrame(
          height: 600,
          padding: EdgeInsets.only(left: 24.w, right: 24.w, top: 20.w),
          child: Column(
            children: [
              CMText.text('My Items').setSpSize(18).setWeight(.w600),
              4.vGap,
              CMText.text(
                widget.sell ? 'Select the item you want to sell' : 'Select the item to recycle',
              ).setSpSize(12).setColor(Colors.white70),
              24.vGap,
              Expanded(
                child: _datas.isEmpty
                    ? const AppEmptyHolder.empty(message: 'No items', icon: AppAssets.friendsEmpty)
                    : GridView.builder(
                        padding: EdgeInsets.only(bottom: bottom + 60.w),
                        itemCount: _datas.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 14.w,
                          mainAxisSpacing: 18.w,
                          childAspectRatio: 100.w / 148.w,
                        ),
                        itemBuilder: (context, index) => _item(index),
                      ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 16.w,
          right: 16.w,
          child: CmWidget(
            child: Chimo.image(AppAssets.marketClose, width: 28, height: 28),
          ).setOnTap(() => Get.back()),
        ),
        Positioned(
          bottom: bottom,
          child: GestureDetector(
            onTap: _confirm,
            child: Container(
              width: 327.w,
              height: 48.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AppImage.providerOf(AppAssets.marketBtn)!,
                  fit: BoxFit.fill,
                ),
              ),
              child: CMText.text('Confirm').setSpSize(16).setWeight(.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _item(int index) {
    final item = _datas[index];
    final selected = _selectItem != null && _uid(item) == _uid(_selectItem!);
    return CmWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 100.w,
            height: 100.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AppImage.providerOf(
                  selected ? AppAssets.marketGoodsSmallBgSelect : AppAssets.marketGoodsSmallBg,
                )!,
              ),
            ),
            child: AppImage.image(item.url, width: 78.w, height: 78.w),
          ),
          8.vGap,
          CMText.text(item.name).setSpSize(13).setWeight(.w500).setMaxLines(1),
          4.vGap,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.period > 0)
                CMText.text('${item.period} Days').setSpSize(10).setColor(Colors.white54),
              3.hGap,
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: const ShapeDecoration(shape: StadiumBorder(), color: Color(0x1AFDF652)),
                child: CMText.text(
                  '×${item.count}',
                ).setSpSize(9).setWeight(.w900).setColor(const Color(0xFFFDF652)),
              ),
            ],
          ),
        ],
      ),
    ).setOnTap(() => setState(() => _selectItem = item));
  }

  Future<void> _confirm() async {
    if (widget.sell) {
      if (_selectItem == null) return;
      final result = await GoodsSettingSheet.show(_selectItem!, rate: widget.rate);
      if (result == true) {
        _selectItem = null;
        await _load();
      }
    } else {
      Get.back(result: _selectItem);
    }
  }
}

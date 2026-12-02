import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../app/app_jumper.dart';
import '../../../app/chimo_api.dart';
import '../../../common/constants/app_assets.dart';
import '../../../common/models/server_client/merch/gacha.pb.dart';
import '../../../common/models/server_client/merch/merch.pb.dart';
import '../../../common/theme/app_colors.dart';
import '../../../common/theme/app_dialog.dart';
import '../../../common/utils/app_toast.dart';
import '../../../common/utils/chimo.dart';
import '../../../common/widgets/app_image.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../widgets/count_input_widget.dart';
import '../widgets/mine_goods_sheet.dart';

/// 物品回收。对齐 joyride `GoodsRecyclePage`。
class GoodsRecyclePage extends StatefulWidget {
  const GoodsRecyclePage({super.key});

  @override
  State<GoodsRecyclePage> createState() => _GoodsRecyclePageState();
}

class _GoodsRecyclePageState extends State<GoodsRecyclePage> {
  var _balance = 0;
  var _preBalance = 0;
  final _itemInfos = <ItemInfo>[];
  final _itemCountMap = <String, int>{};

  String _uid(ItemInfo item) => '${item.id}_${item.period}_${item.type.name}';

  @override
  void initState() {
    super.initState();
    _requestBalance();
  }

  Future<void> _requestBalance() async {
    final rsp = await ChimoApis.merch.gachaBalance();
    if (rsp.ok && rsp.data != null) {
      _balance = rsp.data!.balance.toInt();
      if (mounted) setState(() {});
    }
  }

  RecycleReq _buildReq() {
    final req = RecycleReq.create();
    for (final item in _itemInfos) {
      req.items.add(
        RecycleItem(
          id: item.id,
          type: item.type,
          period: item.period,
          num: _itemCountMap[_uid(item)] ?? 1,
        ),
      );
    }
    return req;
  }

  Future<void> _requestPreBalance() async {
    AppDialog.blockingProgress();
    final rsp = await ChimoApis.merch.preRecycle(_buildReq());
    AppJumper.backIfPossible();
    if (rsp.ok && rsp.data != null) {
      _preBalance = rsp.data!.totalCoins.toInt();
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Failed' : rsp.message);
    }
    if (mounted) setState(() {});
  }

  Future<void> _requestRecycle() async {
    AppDialog.blockingProgress();
    final rsp = await ChimoApis.merch.recycle(_buildReq());
    AppJumper.backIfPossible();
    if (rsp.ok) {
      _preBalance = 0;
      _itemInfos.clear();
      _itemCountMap.clear();
      await _requestBalance();
    } else {
      AppToast.info(rsp.message.trim().isEmpty ? 'Failed' : rsp.message);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: const Color(0xFF0A0A14),
      extendBody: true,
      resizeToAvoidBottomInset: true,
      backdrop: Chimo.image(AppAssets.marketGoodsBg, fit: BoxFit.fitWidth),
      appBar: const AppNavBar(
        title: 'Recycle',
        titleStyle: TextStyle(
          color: AppColors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height:
                          MediaQuery.paddingOf(context).top +
                          kToolbarHeight +
                          24.w,
                    ),
                    _shards,
                    SizedBox(height: 24.w),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 9,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 24.w,
                        childAspectRatio: 108 / 134,
                      ),
                      itemBuilder: (context, index) => _item(index),
                    ),
                  ],
                ),
              ),
            ),
            _tips,
            SizedBox(height: 10.w),
            GestureDetector(
              onTap: _requestRecycle,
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
                child: Text(
                  'Recycle',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ],
        ),
      ),
    );
  }

  Widget get _shards => Container(
    height: 32.w,
    padding: EdgeInsets.only(left: 36.w, right: 43.w),
    decoration: BoxDecoration(
      color: Colors.white10,
      borderRadius: BorderRadius.circular(18.w),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Chimo.image(AppAssets.marketRecycleIcon, width: 18, height: 18),
        SizedBox(width: 4.w),
        Text(
          'Shards',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 14.sp,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          '$_balance',
          style: TextStyle(
            color: const Color(0xFFFDF652),
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget get _tips => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        'You will receive: ',
        style: TextStyle(
          color: AppColors.white,
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      SizedBox(width: 5.w),
      Chimo.image(AppAssets.marketRecycleIcon, width: 20, height: 20),
      SizedBox(width: 4.w),
      Text(
        '$_preBalance',
        style: TextStyle(
          color: const Color(0xFFFDF652),
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _item(int index) {
    if (index >= _itemInfos.length) {
      return GestureDetector(
        onTap: () async {
          final result = await MineGoodsSheet.show<ItemInfo>(
            sell: false,
            selectedInfos: _itemInfos,
          );
          if (result != null) {
            _itemInfos.add(result.deepCopy());
            await _requestPreBalance();
            setState(() {});
          }
        },
        child: Column(
          children: [
            AppImage.image(
              AppAssets.marketRecycleEmpty,
              width: 108.w,
              height: 108.w,
              fit: BoxFit.fill,
            ),
            SizedBox(height: 8.w),
            Text(
              'Add',
              style: TextStyle(color: Colors.white54, fontSize: 12.sp),
            ),
          ],
        ),
      );
    }
    final itemInfo = _itemInfos[index];
    return Column(
      children: [
        Container(
          width: 108.w,
          height: 108.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AppImage.providerOf(AppAssets.marketRecycleItemBg)!,
            ),
          ),
          child: AppImage.image(itemInfo.url, width: 80.w, height: 80.w),
        ),
        const Spacer(),
        SizedBox(
          width: 108.w,
          child: CountInputWidget(
            key: ValueKey(_uid(itemInfo)),
            minCount: 0,
            maxCount: min(itemInfo.count, 99),
            itemH: 20.w,
            defValue: _itemCountMap[_uid(itemInfo)] ?? 1,
            valueChanged: (value) {
              _itemCountMap[_uid(itemInfo)] = value;
              if (value == 0) {
                _itemCountMap.remove(_uid(itemInfo));
                _itemInfos.remove(itemInfo);
              }
              _requestPreBalance();
            },
          ),
        ),
      ],
    );
  }
}

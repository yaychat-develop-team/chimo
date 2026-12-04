import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:chimo/common/theme/cm_button.dart';
import 'package:flutter/material.dart';

import '../../../../../app/chimo_api.dart';
import '../../../../../common/constants/app_assets.dart';
import '../../../../../common/extensions/wire_view.dart';
import '../../../../../common/models/server_client/user.pb.dart';
import '../../../../../common/theme/app_colors.dart';
import '../../../../../common/theme/cm_text.dart';
import '../../../../../common/utils/app_toast.dart';
import '../../../../../common/utils/chimo.dart';
import '../../../../../common/widgets/gender_age_chip.dart';
import '../../../../../common/widgets/app_loading.dart';
import 'package:chimo/common/extensions/cm_mix.dart';

/// Host 嘉宾池编辑面板（嵌在 Host Control 底部弹层内）。对齐设计图 Expand My Guest Pool。
class HeartLinkGsPoolPanel extends StatefulWidget {
  const HeartLinkGsPoolPanel({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<HeartLinkGsPoolPanel> createState() => _HeartLinkGsPoolPanelState();
}

class _HeartLinkGsPoolPanelState extends State<HeartLinkGsPoolPanel> {
  final _selected = <Int64>{};
  final _search = TextEditingController();
  List<User> _pool = [];
  List<User> _searchList = [];
  var _loading = true;
  var _searching = false;
  var _saving = false;
  var _searchSeq = 0;
  Timer? _searchDebounce;

  bool get _isSearching => _search.text.trim().isNotEmpty;

  List<User> get _showList => _isSearching ? _searchList : _pool;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final common = await ChimoApis.heartLink.queryCommonGs();
    final mine = await ChimoApis.heartLink.listGsPool();
    if (!mounted) return;
    if (!mine.ok && !common.ok) {
      setState(() => _loading = false);
      AppToast.error(
        mine.message.isNotEmpty
            ? mine.message
            : (common.message.isEmpty ? 'Failed to load' : common.message),
      );
      return;
    }
    final users = <User>[];
    final seen = <int>{};
    if (mine.ok && mine.data != null) {
      for (final item in mine.data!.result) {
        if (!item.hasUser()) continue;
        final id = item.user.id.toInt();
        if (id <= 0 || seen.contains(id)) continue;
        seen.add(id);
        users.add(item.user);
        _selected.add(item.user.id);
      }
    }
    if (common.ok && common.data != null) {
      for (final item in common.data!.result) {
        if (!item.hasUser()) continue;
        final id = item.user.id.toInt();
        if (id <= 0 || seen.contains(id)) continue;
        seen.add(id);
        users.add(item.user);
      }
    }
    setState(() {
      _pool = users;
      _loading = false;
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _searchList = [];
        _searching = false;
      });
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 350), () => _doSearch(value));
  }

  Future<void> _doSearch(String key) async {
    final text = key.trim();
    if (text.isEmpty) {
      setState(() {
        _searchList = [];
        _searching = false;
      });
      return;
    }
    final seq = ++_searchSeq;
    setState(() => _searching = true);
    final result = await ChimoApis.heartLink.searchGs(text);
    if (!mounted || seq != _searchSeq) return;
    if (!result.ok) {
      setState(() => _searching = false);
      AppToast.error(result.message.isEmpty ? 'Search failed' : result.message);
      return;
    }
    setState(() {
      _searching = false;
      _searchList = result.data?.userList ?? [];
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_selected.isEmpty) {
      AppToast.info('Select at least one guest');
      return;
    }
    setState(() => _saving = true);
    final result = await ChimoApis.heartLink.saveGsPool(_selected.toList());
    if (!mounted) return;
    setState(() => _saving = false);
    if (!result.ok) {
      AppToast.error(result.message.isEmpty ? 'Save failed' : result.message);
      return;
    }
    AppToast.success('Saved');
    widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        12.vGap,
        Row(
          children: [
            CmButton(
              const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 18),
              width: 48,
              height: 48,
              onTap: widget.onBack,
            ),
            Expanded(
              child: CMText.text(
                'Expand My Guest Pool',
              ).setSpSize(16).setWeight(.w700).setTextAlign(.center),
            ),
            48.hGap,
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
          child: CMText.text(
            "Add familiar hosts to your pool, and we'll prioritize notifying you when they're online.",
          ).setSpSize(12).setColor(AppColors.gray9A9A9A).setHeight(1.35).setTextAlign(.center),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _search,
            style: const TextStyle(color: AppColors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search by User ID or Nickname',
              hintStyle: const TextStyle(color: AppColors.gray9A9A9A, fontSize: 13),
              filled: true,
              fillColor: AppColors.white8,
              prefixIcon: UnconstrainedBox(
                child: Chimo.image(
                  AppAssets.msgSearch,
                  width: 20,
                  height: 20,
                  color: AppColors.gray9A9A9A,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: _doSearch,
            onChanged: _onSearchChanged,
          ),
        ),
        8.vGap,
        Expanded(
          child: _loading || _searching
              ? const AppLoading()
              : _showList.isEmpty
              ? Center(child: CMText.text('No guests').setColor(AppColors.gray9A9A9A))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                  itemCount: _showList.length,
                  itemBuilder: (_, i) => _row(_showList[i]),
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: GestureDetector(
              onTap: _saving ? null : _save,
              child: Opacity(
                opacity: _saving ? 0.6 : 1,
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: AppColors.primaryGradient,
                  ),
                  child: CMText.text(
                    _saving ? 'Saving...' : 'Save',
                  ).setSpSize(15).setWeight(.w700).setColor(AppColors.black1F2518),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(User user) {
    final selected = _selected.contains(user.id);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            _selected.remove(user.id);
          } else {
            _selected.add(user.id);
            if (_isSearching && !_pool.any((e) => e.id == user.id)) {
              _pool = [user, ..._pool];
            }
          }
        });
      },
      child: Container(
        height: 68,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [
                    AppColors.green00F875.withValues(alpha: 0),
                    AppColors.green00F875.withValues(alpha: 0.12),
                  ],
                )
              : null,
        ),
        child: Row(
          children: [
            Chimo.image(
              user.avatar,
              width: 42,
              height: 42,
              circle: true,
              fallbackAsset: AppAssets.avatarPlace,
            ),
            10.hGap,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: CMText.text(
                          user.nickname.trim().isEmpty ? 'Guest' : user.nickname,
                        ).setSpSize(14).setWeight(.w600).setMaxLines(1).setOverflow(.ellipsis),
                      ),
                      if (user.genderKnown) ...[
                        4.hGap,
                        GenderAgeChip(isMale: user.male, age: user.age),
                      ],
                    ],
                  ),
                  4.vGap,
                  CMText.text('ID: ${user.id}').setSpSize(11).setColor(AppColors.gray9A9A9A),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? AppColors.green00F875 : AppColors.white30,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

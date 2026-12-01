/// 分页列表状态（给 StatefulWidget / 局部 setState 用）。
///
/// 与 [PagedListLogic] 同职责，但不绑 GetX：页面只提供 [fetch] 和刷新回调。
///
/// ```dart
/// final _pager = Pager<WantListingItem>();
///
/// Future<void> _load(bool init) => _pager.load(
///   init,
///   fetchData: (page) async {
///     final rsp = await ChimoApis.merch.wantList(page);
///     if (!rsp.ok || rsp.data == null) return null;
///     return rsp.data!.items;
///   },
///   stateChanged: () {
///     if (mounted) setState(() {});
///   },
/// );
///
/// // AppPullRefresh
/// // onRefresh: () => _load(true),
/// // onLoadMore: () => _load(false),
/// // hasMore: _pager.hasMore,
/// // loadingMore: _pager.loadingMore,
/// ```
class PagerHelper<T> {
  PagerHelper({this.pageSize = 20});

  final int pageSize;

  int pageNum = 1;
  bool hasMore = false;
  bool loading = true;
  bool loadingMore = false;
  final List<T> datas = [];

  /// [fetchData] 返回 `null` 视为失败：不改列表，只收起 loading。
  Future<void> load(
    bool init, {
    required Future<List<T>?> Function(int pageNum) fetchData,
    void Function()? stateChanged,
  }) async {
    if (init) {
      pageNum = 1;
      loading = true;
    } else {
      if (!hasMore || loadingMore) return;
      loadingMore = true;
    }
    stateChanged?.call();

    final list = await fetchData(pageNum);
    if (list != null) {
      if (init) {
        datas
          ..clear()
          ..addAll(list);
      } else {
        datas.addAll(list);
      }
      pageNum++;
      hasMore = list.length >= pageSize;
    }

    loading = false;
    loadingMore = false;
    stateChanged?.call();
  }
}

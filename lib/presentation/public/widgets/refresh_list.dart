import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

import 'app_loader.dart';

/// The scroll container of every data screen: pull-to-refresh, bottom-inset
/// padding, always-scrollable physics (so refresh works on short or empty
/// content) and optional "load the next page" when the user nears the end. An EMPTY list has no pull-to-refresh.
class RefreshList extends StatefulWidget {
  /// Content of the list, already laid out as widgets.
  final List<Widget> children;

  /// Reloads the screen; must complete when the NETWORK call settles.
  final Future<void> Function() onRefresh;

  /// Fetches the next page when the user scrolls near the end; null disables paging.
  final VoidCallback? onLoadMore;

  /// True while the next page is loading — a platform spinner row is appended.
  final bool isLoadingMore;

  /// Space around the content before the bottom inset is added.
  final EdgeInsets padding;

  /// Space between consecutive [children].
  final double gap;

  /// True to use [padding] exactly as given, without the extra top gap and bottom system inset added otherwise.
  final bool exactPadding;

  /// Controller of the list's scroll, when the screen needs the offset (a shadow under the header, "back to top"); the
  /// list creates its own when null.
  final ScrollController? controller;

  /// True when the load failed: with no [children], [errorPlaceholder] is shown instead of [emptyPlaceholder].
  final bool isError;

  /// Shown (still scrollable, so pull-to-refresh works) when [children] is empty and [isError] is true.
  final Widget? errorPlaceholder;

  /// Shown, still and without pull-to-refresh, when [children] is empty and [isError] is false.
  final Widget? emptyPlaceholder;

  /// Builds the list.
  const RefreshList({
    super.key,
    required this.children,
    required this.onRefresh,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.gap = 12,
    this.exactPadding = false,
    this.isError = false,
    this.errorPlaceholder,
    this.emptyPlaceholder,
  });

  @override
  State<RefreshList> createState() => _RefreshListState();
}

/// Owns the scroll controller that detects "near the end".
class _RefreshListState extends State<RefreshList> {
  /// The list's own controller, used when the screen passes none.
  final _own = ScrollController();

  /// Controller observed for the load-more trigger.
  ScrollController get _controller => widget.controller ?? _own;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(RefreshList old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own).removeListener(_onScroll);
      _controller.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _own.dispose();
    super.dispose();
  }

  /// Asks for the next page once less than 300 logical pixels remain.
  void _onScroll() {
    if (widget.onLoadMore == null || widget.isLoadingMore) return;
    if (_controller.position.extentAfter < 300) widget.onLoadMore!();
  }

  /// What to show in place of an empty list: the error placeholder after a failed load, the empty one otherwise.
  Widget? get _placeholder => widget.isError ? widget.errorPlaceholder : widget.emptyPlaceholder;

  @override
  Widget build(BuildContext context) {
    // An empty list is still: no pull-to-refresh on it at all (a failed load keeps it, to try again).
    if (widget.children.isEmpty && !widget.isError && widget.emptyPlaceholder != null) return widget.emptyPlaceholder!;
    return RefreshIndicator(
      color: theme.primary,
      backgroundColor: theme.cardColor,
      onRefresh: widget.onRefresh,
      elevation: 0.1,
      child: widget.children.isEmpty && _placeholder != null
          ? _placeholder!
          : ListView.separated(
              controller: _controller,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: widget.exactPadding
                  ? widget.padding
                  : EdgeInsets.fromLTRB(
                      widget.padding.left,
                      widget.padding.top + 8.h,
                      widget.padding.right,
                      widget.padding.bottom + 16.h + ScreenSize.bottomInset(context),
                    ),
              itemCount: widget.children.length + (widget.isLoadingMore ? 1 : 0),
              separatorBuilder: (_, _) => widget.gap.h.height,
              itemBuilder: (_, i) => i < widget.children.length
                  ? widget.children[i]
                  : Padding(
                      padding: 12.h.vertical,
                      // The platform's own spinner: the iOS wheel on iOS, the green ring on Android.
                      child: Center(child: AppLoader(size: 24.w)),
                    ),
            ),
    );
  }
}

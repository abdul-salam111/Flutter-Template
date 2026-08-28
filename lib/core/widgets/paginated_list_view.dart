import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/presentation/pagination/pagination_notifier.dart';
import '../shared/presentation/pagination/pagination_state.dart';
import '../utils/failure_mapper.dart';
import 'empty_state_widget.dart';
import 'error_state_widget.dart';
import 'loading_indicator.dart';

/// Infinite-scroll list wired to a [paginationNotifierProvider] — fetches
/// the first page on mount, fetches the next page when the user scrolls
/// near the bottom, and renders the standard loading / empty / error
/// states so individual features don't have to rebuild this every time.
class PaginatedListView<T> extends ConsumerStatefulWidget {
  final NotifierProvider<PaginationNotifier<T>, PaginationState<T>> provider;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget? separator;
  final EdgeInsetsGeometry? padding;
  final Widget? emptyWidget;

  /// Distance in pixels from the bottom of the list at which the next
  /// page is requested.
  final double loadMoreThreshold;

  const PaginatedListView({
    super.key,
    required this.provider,
    required this.itemBuilder,
    this.separator,
    this.padding,
    this.emptyWidget,
    this.loadMoreThreshold = 200,
  });

  @override
  ConsumerState<PaginatedListView<T>> createState() => _PaginatedListViewState<T>();
}

class _PaginatedListViewState<T> extends ConsumerState<PaginatedListView<T>> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(widget.provider.notifier).fetchFirstPage());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - widget.loadMoreThreshold) {
      ref.read(widget.provider.notifier).fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);
    final notifier = ref.read(widget.provider.notifier);

    if (state.status == PaginationStatus.loadingFirstPage) {
      return const LoadingIndicator();
    }

    if (state.status == PaginationStatus.failure && state.items.isEmpty) {
      return ErrorStateWidget(
        message: state.failure != null
            ? AppFailureMapper.map(state.failure!).message
            : 'Something went wrong',
        onRetry: notifier.fetchFirstPage,
      );
    }

    if (state.items.isEmpty) {
      return widget.emptyWidget ?? const EmptyStateWidget();
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: ListView.separated(
        controller: _scrollController,
        padding: widget.padding,
        itemCount: state.items.length + (state.hasReachedMax ? 0 : 1),
        separatorBuilder: (_, __) => widget.separator ?? const SizedBox.shrink(),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LoadingIndicator(size: 24),
            );
          }
          return widget.itemBuilder(context, state.items[index]);
        },
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' hide State;
import '../../domain/failures/failure.dart';
import 'pagination_state.dart';

/// Generic infinite-scroll pagination notifier — the Riverpod equivalent
/// of this template's Bloc-sibling `PaginationCubit<T>`.
///
/// ## How to use
/// Not registered globally — like its Bloc-sibling `PaginationCubit`, it
/// closes over one usecase call, so build its provider per-screen:
///
/// ```dart
/// late final productsPaginationProvider = paginationNotifierProvider<ProductEntity>(
///   fetchPage: (page) => ref.read(getProductsUsecaseProvider)(
///     PaginationParams(page: page, limit: 20),
///   ),
/// );
/// ```
///
/// Pair it with [PaginatedListView] to get the scroll-triggered
/// `fetchNextPage()` calls and standard loading/empty/error UI for free.
class PaginationNotifier<T> extends Notifier<PaginationState<T>> {
  final Future<Either<Failure, List<T>>> Function(int page) fetchPage;
  final int pageSize;

  PaginationNotifier({required this.fetchPage, this.pageSize = 20});

  @override
  PaginationState<T> build() => const PaginationState();

  Future<void> fetchFirstPage() async {
    state = state.copyWith(status: PaginationStatus.loadingFirstPage, page: 0, failure: null);
    final result = await fetchPage(1);
    result.fold(
      (failure) =>
          state = state.copyWith(status: PaginationStatus.failure, failure: failure),
      (items) => state = PaginationState<T>(
        items: items,
        status: PaginationStatus.success,
        page: 1,
        hasReachedMax: items.length < pageSize,
      ),
    );
  }

  Future<void> fetchNextPage() async {
    if (state.hasReachedMax || state.status == PaginationStatus.loadingNextPage) return;

    state = state.copyWith(status: PaginationStatus.loadingNextPage, failure: null);
    final nextPage = state.page + 1;
    final result = await fetchPage(nextPage);
    result.fold(
      (failure) =>
          state = state.copyWith(status: PaginationStatus.failure, failure: failure),
      (items) => state = state.copyWith(
        items: [...state.items, ...items],
        status: PaginationStatus.success,
        page: nextPage,
        hasReachedMax: items.length < pageSize,
      ),
    );
  }

  Future<void> refresh() => fetchFirstPage();
}

/// Builds a fresh [PaginationNotifier]/[PaginationState] provider pair for
/// one screen. Store the result in a `late final` field (e.g. in a
/// [ConsumerStatefulWidget]'s `State`) — don't call this inside `build()`,
/// it must return the same provider instance across rebuilds.
NotifierProvider<PaginationNotifier<T>, PaginationState<T>> paginationNotifierProvider<T>({
  required Future<Either<Failure, List<T>>> Function(int page) fetchPage,
  int pageSize = 20,
}) {
  return NotifierProvider<PaginationNotifier<T>, PaginationState<T>>(
    () => PaginationNotifier<T>(fetchPage: fetchPage, pageSize: pageSize),
  );
}

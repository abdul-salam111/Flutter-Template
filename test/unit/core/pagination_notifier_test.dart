import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/shared/domain/failures/failure.dart';
import 'package:flutter_template/core/shared/presentation/pagination/pagination_notifier.dart';
import 'package:flutter_template/core/shared/presentation/pagination/pagination_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

void main() {
  group('PaginationNotifier', () {
    test('fetchFirstPage transitions loading -> success with items', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = paginationNotifierProvider<int>(
        pageSize: 2,
        fetchPage: (page) async => const Right([1, 2]),
      );

      final statuses = <PaginationStatus>[];
      container.listen(provider, (previous, next) => statuses.add(next.status));

      await container.read(provider.notifier).fetchFirstPage();

      expect(statuses, [PaginationStatus.loadingFirstPage, PaginationStatus.success]);
      final state = container.read(provider);
      expect(state.items, [1, 2]);
      expect(state.page, 1);
      // Returned exactly pageSize items, so more may exist.
      expect(state.hasReachedMax, isFalse);
    });

    test('fetchNextPage appends items and sets hasReachedMax when a short page returns', () async {
      var callCount = 0;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = paginationNotifierProvider<int>(
        pageSize: 2,
        fetchPage: (page) async {
          callCount++;
          if (page == 1) return const Right([1, 2]);
          return const Right([3]); // shorter than pageSize -> last page
        },
      );

      final notifier = container.read(provider.notifier);
      await notifier.fetchFirstPage();
      await notifier.fetchNextPage();

      expect(callCount, 2);
      final state = container.read(provider);
      expect(state.items, [1, 2, 3]);
      expect(state.page, 2);
      expect(state.hasReachedMax, isTrue);
    });

    test('fetchNextPage is a no-op once hasReachedMax is true', () async {
      var callCount = 0;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = paginationNotifierProvider<int>(
        pageSize: 2,
        fetchPage: (page) async {
          callCount++;
          return const Right([1]); // always short -> reaches max on page 1
        },
      );

      final notifier = container.read(provider.notifier);
      await notifier.fetchFirstPage();
      expect(container.read(provider).hasReachedMax, isTrue);

      await notifier.fetchNextPage();
      expect(callCount, 1); // second call never happened
    });

    test('a failure surfaces on state without clearing previously loaded items', () async {
      var callCount = 0;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = paginationNotifierProvider<int>(
        pageSize: 2,
        fetchPage: (page) async {
          callCount++;
          if (callCount == 1) return const Right([1, 2]);
          return const Left(ServerFailure('boom'));
        },
      );

      final notifier = container.read(provider.notifier);
      await notifier.fetchFirstPage();
      await notifier.fetchNextPage();

      final state = container.read(provider);
      expect(state.status, PaginationStatus.failure);
      expect(state.failure, isA<ServerFailure>());
      expect(state.items, [1, 2]); // untouched
    });
  });
}

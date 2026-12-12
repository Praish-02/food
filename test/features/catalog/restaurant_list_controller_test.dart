import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/catalog/application/restaurant_list_controller.dart';
import 'package:food/features/catalog/data/restaurant_query.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';

/// A server that waits. Each request stays open until the test answers it,
/// so the test decides in which order the answers arrive.
class SlowServer {
  late final FakeServer server = FakeServer((_) {
    final answer = Completer<ResponseBody>();
    _open.add(answer);
    return answer.future;
  });
  final List<Completer<ResponseBody>> _open = [];

  int get requestCount => server.requests.length;

  Map<String, String> query(int request) =>
      server.requests[request].uri.queryParameters;

  Future<void> answer(int request, Object body, {int status = 200}) async {
    _open[request].complete(FakeServer.json(body, status: status));
    await settle();
  }
}

/// Lets everything that is ready to run, run. Doesn't depend on how fast the
/// computer is, unlike waiting for a number of milliseconds.
Future<void> settle() => pumpEventQueue();

void main() {
  late SlowServer slow;
  late ProviderContainer container;

  RestaurantListState state() => container.read(restaurantListProvider);
  RestaurantListController controller() =>
      container.read(restaurantListProvider.notifier);
  List<int> ids() => [for (final restaurant in state().items) restaurant.id];

  setUp(() {
    slow = SlowServer();
    container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(slow.server.dio)],
    );
    addTearDown(container.dispose);
  });

  /// Opens the list and answers the first page.
  Future<void> openWith(Map<String, dynamic> firstPage) async {
    state();
    await settle();
    await slow.answer(0, firstPage);
  }

  test('loads the first page by itself', () async {
    expect(state().isLoading, isTrue);
    expect(state().isEmpty, isFalse); // loading is not the same as empty
    await settle();
    expect(slow.requestCount, 1);

    await slow.answer(0, pageJson([1, 2], count: 2));
    expect(state().isLoading, isFalse);
    expect(ids(), [1, 2]);
    expect(state().count, 2);
  });

  test('isEmpty when nothing matches', () async {
    await openWith(pageJson([]));
    expect(state().isEmpty, isTrue);
  });

  group('loadMore', () {
    test('adds pages and stops when next is null', () async {
      await openWith(pageJson([1, 2], count: 3, hasMore: true));

      unawaited(controller().loadMore());
      await settle();
      expect(state().isLoadingMore, isTrue);
      expect(slow.query(1), {'page': '2', 'page_size': '10'});
      await slow.answer(1, pageJson([3], count: 3));
      expect(ids(), [1, 2, 3]);
      expect(state().isLoadingMore, isFalse);
      expect(state().hasMore, isFalse);

      await controller().loadMore();
      expect(slow.requestCount, 2); // no third request
    });

    test('many calls while scrolling send one request', () async {
      await openWith(pageJson([1], hasMore: true));
      for (var i = 0; i < 5; i++) {
        unawaited(controller().loadMore());
        await settle(); // the request is on its way, and the user scrolls on
      }
      expect(slow.requestCount, 2);
      expect(slow.server.requests[1].cancelToken!.isCancelled, isFalse);
    });

    test('does not disturb a refresh', () async {
      await openWith(pageJson([1], hasMore: true));
      unawaited(controller().refresh());
      await settle();
      await controller().loadMore();
      await settle();
      expect(slow.requestCount, 2);
      await slow.answer(1, pageJson([5]));
      expect(ids(), [5]);
    });

    test('does not show a restaurant twice', () async {
      await openWith(pageJson([1, 2], hasMore: true));
      unawaited(controller().loadMore());
      await settle();
      await slow.answer(1, pageJson([2, 3]));
      expect(ids(), [1, 2, 3]);
    });

    test('a failed page keeps the list and can be tried again', () async {
      await openWith(pageJson([1], hasMore: true));
      unawaited(controller().loadMore());
      await settle();
      await slow.answer(1, {'detail': 'Server problem'}, status: 500);
      expect(ids(), [1]);
      expect(state().error, isNull);
      expect(state().loadMoreError?.message, 'Server problem');

      unawaited(controller().loadMore());
      await settle();
      expect(state().loadMoreError, isNull);
      expect(slow.query(2), {'page': '2', 'page_size': '10'}); // the same page again
      await slow.answer(2, pageJson([2]));
      expect(ids(), [1, 2]);
    });

    test('a page that no longer exists is the end of the list', () async {
      await openWith(pageJson([1], hasMore: true));
      unawaited(controller().loadMore());
      await settle();
      await slow.answer(1, {'detail': 'Invalid page.'}, status: 404);
      expect(state().hasMore, isFalse);
      expect(state().loadMoreError, isNull);
    });
  });

  group('updateQuery', () {
    const noodles = RestaurantQuery(categorySlug: 'noodles');

    test('starts again at page 1 with the new filters', () async {
      await openWith(pageJson([1], hasMore: true));
      unawaited(controller().loadMore());
      await settle();
      await slow.answer(1, pageJson([2], hasMore: true));
      expect(state().page, 2);

      unawaited(controller().updateQuery(noodles));
      expect(state().isLoading, isTrue);
      expect(ids(), isEmpty);
      await settle();
      expect(slow.query(2), {
        'category': 'noodles',
        'page': '1',
        'page_size': '10',
      });
      await slow.answer(2, pageJson([9]));
      expect(ids(), [9]);
      expect(state().page, 1);
      expect(state().query, noodles);
    });

    test('the same query again sends nothing', () async {
      await openWith(pageJson([1]));
      await controller().updateQuery(const RestaurantQuery());
      await settle();
      expect(slow.requestCount, 1);
    });

    test('right after opening, only the new query is sent', () async {
      state();
      unawaited(controller().updateQuery(noodles));
      await settle();
      expect(slow.requestCount, 1);
      expect(slow.query(0)['category'], 'noodles');
    });

    test('a late answer for an older search is ignored', () async {
      await openWith(pageJson([1]));
      unawaited(controller().updateQuery(const RestaurantQuery(search: 'piz')));
      await settle();
      unawaited(controller().updateQuery(const RestaurantQuery(search: 'pizza')));
      await settle();
      expect(slow.server.requests[1].cancelToken!.isCancelled, isTrue);
      // Cancelling is not an error: the list just keeps loading.
      expect(state().error, isNull);
      expect(state().isLoading, isTrue);

      await slow.answer(2, pageJson([50]));
      await slow.answer(1, pageJson([99])); // "piz" arrives last
      expect(ids(), [50]);
      expect(state().error, isNull);
    });

    test('a new search during loadMore drops the old page', () async {
      await openWith(pageJson([1], hasMore: true));
      unawaited(controller().loadMore());
      await settle();
      unawaited(controller().updateQuery(noodles));
      await settle();
      await slow.answer(1, pageJson([2]));
      await slow.answer(2, pageJson([9]));
      expect(ids(), [9]);
      expect(state().isLoadingMore, isFalse);
    });
  });

  group('refresh', () {
    test('keeps the old list until the new one arrives', () async {
      await openWith(pageJson([1, 2]));
      unawaited(controller().refresh());
      await settle();
      expect(state().isLoading, isTrue);
      expect(ids(), [1, 2]);
      await slow.answer(1, pageJson([3]));
      expect(ids(), [3]);
    });

    test('keeps the old list when it fails', () async {
      await openWith(pageJson([1, 2]));
      unawaited(controller().refresh());
      await settle();
      await slow.answer(1, {'detail': 'Server problem'}, status: 500);
      expect(ids(), [1, 2]);
      expect(state().error?.message, 'Server problem');
    });

    test('recovers after the first page failed', () async {
      state();
      await settle();
      await slow.answer(0, {'detail': 'Server problem'}, status: 500);
      expect(state().error?.message, 'Server problem');
      expect(state().isEmpty, isFalse); // an error is not "nothing found"

      unawaited(controller().refresh());
      await settle();
      expect(state().error, isNull);
      await slow.answer(1, pageJson([1]));
      expect(ids(), [1]);
    });
  });

  test('closing the list cancels its request', () async {
    state();
    await settle();
    container.dispose();
    expect(slow.server.requests.single.cancelToken!.isCancelled, isTrue);
    await slow.answer(0, pageJson([1])); // arrives afterwards: must not crash
  });
}

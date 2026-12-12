import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/catalog/data/catalog_repository.dart';
import 'package:food/features/catalog/data/restaurant_query.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';

void main() {
  /// A repository whose server gives this one answer to everything.
  (CatalogRepository, FakeServer) withAnswer(Object? body, {int status = 200}) {
    final server = FakeServer((_) => FakeServer.json(body, status: status));
    return (CatalogRepository(server.dio), server);
  }

  Future<ApiException> errorOf(Future<Object?> request) async {
    try {
      await request;
    } on ApiException catch (e) {
      return e;
    }
    fail('Expected an ApiException');
  }

  group('paths', () {
    test('home', () async {
      final (repo, server) = withAnswer(homeJson());
      expect((await repo.getHome()).recommended, hasLength(1));
      expect(server.requests.single.uri.toString(), 'http://test/api/v1/home/');
    });

    test('categories is a plain list', () async {
      final (repo, server) = withAnswer([categoryJson(), categoryJson(id: 2)]);
      expect(await repo.getCategories(), hasLength(2));
      expect(server.requests.single.uri.path, '/api/v1/categories/');
    });

    test('one restaurant', () async {
      final (repo, server) = withAnswer(restaurantDetailJson(id: 7));
      expect((await repo.getRestaurant(7)).summary.id, 7);
      expect(server.requests.single.uri.path, '/api/v1/restaurants/7/');
    });
  });

  group('restaurant list', () {
    test('an empty query sends no filters', () async {
      final (repo, server) = withAnswer(pageJson([1]));
      await repo.getRestaurants(const RestaurantQuery());
      expect(server.requests.single.uri.path, '/api/v1/restaurants/');
      expect(server.requests.single.uri.queryParameters, {
        'page': '1',
        'page_size': '10',
      });
    });

    test('a full query sends everything', () async {
      final (repo, server) = withAnswer(pageJson([1]));
      await repo.getRestaurants(
        const RestaurantQuery(
          search: '  chilli & rice ',
          categorySlug: 'noodles',
          isOpen: true,
          isPureVeg: true,
          isFeatured: true,
          ordering: RestaurantOrdering.rating,
        ),
        page: 2,
      );
      expect(server.requests.single.uri.queryParameters, {
        'search': 'chilli & rice',
        'category': 'noodles',
        'is_open': 'true',
        'is_pure_veg': 'true',
        'is_featured': 'true',
        'ordering': '-rating',
        'page': '2',
        'page_size': '10',
      });
    });

    test('reads the page', () async {
      final (repo, _) = withAnswer(pageJson([1, 2], count: 5, hasMore: true));
      final result = await repo.getRestaurants(const RestaurantQuery(), page: 2);
      expect([for (final r in result.items) r.id], [1, 2]);
      expect(result.page, 2);
      expect(result.count, 5);
      expect(result.hasMore, isTrue);

      final (lastRepo, _) = withAnswer(pageJson([3]));
      final last = await lastRepo.getRestaurants(const RestaurantQuery());
      expect(last.hasMore, isFalse);
    });
  });

  group('errors', () {
    test("404 keeps Django's message", () async {
      final (repo, _) = withAnswer({'detail': 'Not found.'}, status: 404);
      final error = await errorOf(repo.getRestaurant(1));
      expect(error.statusCode, 404);
      expect(error.message, 'Not found.');
    });

    test('an invalid filter (400)', () async {
      final (repo, _) = withAnswer(
        {'is_open': ['Must be a valid boolean.']},
        status: 400,
      );
      final error = await errorOf(repo.getRestaurants(const RestaurantQuery()));
      expect(error.message, 'Must be a valid boolean.');
    });

    test('no internet', () async {
      final server = FakeServer((_) => throw const SocketException('offline'));
      final error = await errorOf(CatalogRepository(server.dio).getHome());
      expect(error.isNetworkError, isTrue);
      expect(error.message, contains('internet'));
    });

    test('timeout', () async {
      final server = FakeServer(
        (request) => throw DioException.connectionTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: request,
        ),
      );
      final error = await errorOf(CatalogRepository(server.dio).getHome());
      expect(error.message, contains('too long'));
    });

    test('an answer in an unexpected format does not crash', () async {
      for (final body in [
        {'results': null},
        {'count': 1, 'next': null, 'results': [{'id': 'not a number'}]},
        ['a list instead of an object'],
        null,
      ]) {
        final (repo, _) = withAnswer(body);
        final error = await errorOf(repo.getRestaurants(const RestaurantQuery()));
        expect(error.message, isNotEmpty, reason: '$body');
      }
    });
  });
}

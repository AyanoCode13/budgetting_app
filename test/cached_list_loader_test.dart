import 'package:budget_planner/data/cache/cached_list_loader.dart';
import 'package:budget_planner/data/cache/entity_list_cache.dart';
import 'package:budget_planner/domain/models/income_category.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EntityListCache', () {
    test('round-trips items and fetchedAt', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = EntityListCache(prefs);

      final items = [
        const IncomeCategory(
          id: '1',
          userId: 'u',
          name: 'Salary',
          sortOrder: 0,
        ),
      ];
      final at = DateTime.utc(2026, 4, 1, 12);
      await cache.save(
        EntityCacheKeys.incomeCategories,
        items,
        (e) => e.toCacheJson(),
        fetchedAt: at,
      );

      final loaded = cache.load(
        EntityCacheKeys.incomeCategories,
        IncomeCategory.fromJson,
      );
      expect(loaded, isNotNull);
      expect(loaded!.items.single.name, 'Salary');
      expect(loaded.fetchedAt.toUtc(), at);
      expect(loaded.isFresh(const Duration(minutes: 5), at.add(const Duration(minutes: 1))), isTrue);
      expect(
        loaded.isFresh(
          const Duration(minutes: 5),
          at.add(const Duration(minutes: 6)),
        ),
        isFalse,
      );
    });

    test('clearAll removes entity keys', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = EntityListCache(prefs);
      await cache.save(
        EntityCacheKeys.incomes,
        <IncomeCategory>[],
        (e) => e.toCacheJson(),
      );
      await cache.clearAll();
      expect(cache.load(EntityCacheKeys.incomes, IncomeCategory.fromJson), isNull);
    });
  });

  group('loadCachedList', () {
    test('saves and returns remote on success', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = EntityListCache(prefs);
      final remote = [
        const IncomeCategory(
          id: '1',
          userId: 'u',
          name: 'Salary',
          sortOrder: 0,
        ),
      ];

      final result = await loadCachedList<IncomeCategory>(
        fetch: () async => remote,
        loadSnapshot: () =>
            cache.load(EntityCacheKeys.incomeCategories, IncomeCategory.fromJson),
        saveSnapshot: (items) => cache.save(
          EntityCacheKeys.incomeCategories,
          items,
          (e) => e.toCacheJson(),
        ),
      );

      expect(result, remote);
      expect(
        cache
            .load(EntityCacheKeys.incomeCategories, IncomeCategory.fromJson)!
            .items
            .single
            .name,
        'Salary',
      );
    });

    test('falls back to snapshot when fetch fails', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = EntityListCache(prefs);
      await cache.save(
        EntityCacheKeys.incomeCategories,
        [
          const IncomeCategory(
            id: '1',
            userId: 'u',
            name: 'Cached',
            sortOrder: 0,
          ),
        ],
        (e) => e.toCacheJson(),
      );

      final result = await loadCachedList<IncomeCategory>(
        fetch: () async => throw Exception('offline'),
        loadSnapshot: () =>
            cache.load(EntityCacheKeys.incomeCategories, IncomeCategory.fromJson),
        saveSnapshot: (items) => cache.save(
          EntityCacheKeys.incomeCategories,
          items,
          (e) => e.toCacheJson(),
        ),
      );

      expect(result.single.name, 'Cached');
    });

    test('rethrows when fetch fails and snapshot empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = EntityListCache(prefs);

      expect(
        () => loadCachedList<IncomeCategory>(
          fetch: () async => throw Exception('offline'),
          loadSnapshot: () => cache.load(
            EntityCacheKeys.incomeCategories,
            IncomeCategory.fromJson,
          ),
          saveSnapshot: (items) => cache.save(
            EntityCacheKeys.incomeCategories,
            items,
            (e) => e.toCacheJson(),
          ),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}

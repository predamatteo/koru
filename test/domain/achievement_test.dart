import 'package:flutter_test/flutter_test.dart';
import 'package:koru/domain/entities/achievement.dart';
import 'package:koru/presentation/l10n/model_labels.dart';

import '../_helpers/l10n_test_utils.dart';

final _en = enL10n;

void main() {
  group('kAchievementCatalog', () {
    test('contains exactly 5 entries (MVP catalog)', () {
      expect(kAchievementCatalog.length, 5);
    });

    test('all IDs are unique', () {
      final ids = kAchievementCatalog.map((a) => a.id).toList();
      final unique = ids.toSet();
      expect(unique.length, ids.length,
          reason: 'Duplicate achievement IDs found: $ids');
    });

    test('all IDs are snake_case (matches ^[a-z0-9_]+\$)', () {
      final pattern = RegExp(r'^[a-z0-9_]+$');
      for (final achievement in kAchievementCatalog) {
        expect(
          pattern.hasMatch(achievement.id),
          isTrue,
          reason: 'ID "${achievement.id}" is not snake_case',
        );
      }
    });

    test('all targets are greater than 0', () {
      for (final achievement in kAchievementCatalog) {
        expect(
          achievement.target,
          greaterThan(0),
          reason:
              'Achievement "${achievement.id}" has non-positive target ${achievement.target}',
        );
      }
    });

    test('every AchievementCategory has at least one entry', () {
      for (final category in AchievementCategory.values) {
        final count =
            kAchievementCatalog.where((a) => a.category == category).length;
        expect(
          count,
          greaterThan(0),
          reason: 'Category $category has no achievements',
        );
      }
    });

    test('category counts: discipline=1, setup=4', () {
      int countOf(AchievementCategory c) =>
          kAchievementCatalog.where((a) => a.category == c).length;

      expect(countOf(AchievementCategory.discipline), 1);
      expect(countOf(AchievementCategory.setup), 4);
      // Total must add up to catalog length.
      expect(
        countOf(AchievementCategory.discipline) +
            countOf(AchievementCategory.setup),
        5,
      );
    });

    test('gli id degli achievement rimossi non tornano nel catalogo', () {
      // Sono persistiti in achievements_unlocked: riusarli farebbe apparire
      // "gia' sbloccato" un achievement nuovo su chi usava la tab Focus.
      const retired = {
        'focus_first', 'focus_hour', 'focus_day', 'focus_dedicated',
        'focus_monk', 'streak_focus_7', 'streak_focus_30', 'streak_focus_100',
        'clean_week', 'intentions_50',
      };
      for (final a in kAchievementCatalog) {
        expect(retired.contains(a.id), isFalse, reason: 'id ritirato: ${a.id}');
      }
    });
  });

  group('achievementById', () {
    test('returns the correct Achievement for a known id', () {
      final result = achievementById('setup_first_profile');
      expect(result, isNotNull);
      expect(result!.id, 'setup_first_profile');
      expect(result.title(_en), 'First profile');
      expect(result.category, AchievementCategory.setup);
      expect(result.target, 1);
    });

    test('returns null for an unknown id', () {
      expect(achievementById('nonexistent'), isNull);
    });

    test('returns null for empty id', () {
      expect(achievementById(''), isNull);
    });

    test('is case-sensitive (uppercase does not match)', () {
      expect(achievementById('SETUP_CURATED'), isNull);
    });
  });
}

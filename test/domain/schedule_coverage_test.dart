import 'package:flutter_test/flutter_test.dart';
import 'package:koru/domain/entities/schedule_coverage.dart';

const _weekdays = 1 | 2 | 4 | 8 | 16;
const _allDays = 127;

ScheduleCoverage _cov(
  int days,
  List<({int from, int to})> intervals, {
  bool timeEnabled = true,
}) =>
    ScheduleCoverage(
      dayFlags: days,
      timeEnabled: timeEnabled,
      intervals: intervals,
    );

void main() {
  // Il profilo reale dell'utente: feriali 09–13 e 14–18.
  final deepWork = _cov(_weekdays, [
    (from: 540, to: 780),
    (from: 840, to: 1080),
  ]);

  test('unchanged schedule is not weakening', () {
    expect(
      ScheduleCoverage.isWeakening(
        deepWork,
        _cov(_weekdays, [(from: 840, to: 1080), (from: 540, to: 780)]),
      ),
      isFalse,
    );
  });

  test('removing a slot, a day or all days weakens', () {
    expect(
      ScheduleCoverage.isWeakening(deepWork, _cov(_weekdays, [(from: 540, to: 780)])),
      isTrue,
    );
    expect(
      ScheduleCoverage.isWeakening(
        deepWork,
        _cov(_weekdays & ~1, [(from: 540, to: 780), (from: 840, to: 1080)]),
      ),
      isTrue,
    );
    expect(
      ScheduleCoverage.isWeakening(
        deepWork,
        _cov(0, [(from: 540, to: 780), (from: 840, to: 1080)]),
      ),
      isTrue,
    );
  });

  test('shrinking "all day" to one minute weakens', () {
    final allDay = _cov(_allDays, [(from: 0, to: 0)]);
    expect(
      ScheduleCoverage.isWeakening(allDay, _cov(_allDays, [(from: 540, to: 541)])),
      isTrue,
    );
  });

  test('widening is free: more days, longer slots, all day, no time limit', () {
    expect(
      ScheduleCoverage.isWeakening(
        deepWork,
        _cov(_allDays, [(from: 480, to: 1140)]),
      ),
      isFalse,
    );
    expect(
      ScheduleCoverage.isWeakening(deepWork, _cov(_weekdays, [(from: 0, to: 0)])),
      isFalse,
    );
    expect(
      ScheduleCoverage.isWeakening(
        deepWork,
        _cov(_weekdays, const [], timeEnabled: false),
      ),
      isFalse,
    );
  });

  test('turning the time constraint on narrows an all-day profile', () {
    final noTime = _cov(_weekdays, const [], timeEnabled: false);
    expect(ScheduleCoverage.isWeakening(noTime, deepWork), isTrue);
  });

  test('a slot crossing midnight matches the native semantics', () {
    final night = _cov(_allDays, [(from: 1320, to: 360)]); // 22:00 → 06:00
    expect(
      ScheduleCoverage.isWeakening(night, _cov(_allDays, [(from: 1320, to: 0)])),
      isTrue,
    );
    expect(
      ScheduleCoverage.isWeakening(night, _cov(_allDays, [(from: 1200, to: 420)])),
      isFalse,
    );
  });
}

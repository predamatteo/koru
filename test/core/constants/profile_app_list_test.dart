import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/profile_types.dart';

void main() {
  const block = BlockingMode.blocklist;
  const allow = BlockingMode.allowlist;
  bool w(int m, Set<String> a, Set<String> b) =>
      ProfileAppList.isWeakening(m, a, b);

  test('blocklist: togliere allenta, aggiungere no', () {
    expect(w(block, {'a', 'b'}, {'a'}), isTrue);
    expect(w(block, {'a'}, {'a', 'b'}), isFalse);
  });

  test('allowlist: aggiungere allenta, togliere no', () {
    expect(w(allow, {'a'}, {'a', 'b'}), isTrue);
    expect(w(allow, {'a', 'b'}, {'a'}), isFalse);
  });

  test('allowlist vuota = non blocca nulla: i bordi si invertono', () {
    expect(w(allow, {'a'}, {}), isTrue);
    expect(w(allow, {}, {'a'}), isFalse);
  });

  test('ProfileExtras: solo spegnere una regola indebolisce', () {
    const on = ProfileExtras(blockAdultSites: true);
    expect(on.isWeakenedBy(ProfileExtras.none), isTrue);
    expect(ProfileExtras.none.isWeakenedBy(on), isFalse);
    expect(on.isWeakenedBy(on.copyWith(muteNotifications: true)), isFalse);
  });
}

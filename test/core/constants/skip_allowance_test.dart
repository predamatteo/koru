import 'package:flutter_test/flutter_test.dart';
import 'package:koru/core/constants/profile_types.dart';

/// [SkipAllowance.isWeakening] decide da sola quali modifiche al budget di
/// skip passano dalla sfida di sblocco. L'invariante della sfida — si gatea
/// SOLO la direzione che indebolisce — vive qui.
///
/// Il caso che rende necessario un test: `unlimited` vale `-1` ma è il valore
/// PIÙ permissivo di tutti. Un confronto numerico ingenuo lo leggerebbe come
/// il più severo, e "togli il tetto" — l'indebolimento più grosso possibile —
/// sarebbe l'unico a non chiedere il puzzle.
void main() {
  group('SkipAllowance.isWeakening', () {
    test('alzare il numero di skip indebolisce', () {
      expect(SkipAllowance.isWeakening(1, 3), isTrue);
      expect(SkipAllowance.isWeakening(SkipAllowance.none, 1), isTrue);
    });

    test('togliere il tetto è il massimo indebolimento', () {
      expect(SkipAllowance.isWeakening(5, SkipAllowance.unlimited), isTrue);
      expect(
        SkipAllowance.isWeakening(SkipAllowance.none, SkipAllowance.unlimited),
        isTrue,
      );
    });

    test('abbassare il numero di skip rafforza, quindi è gratis', () {
      expect(SkipAllowance.isWeakening(3, 1), isFalse);
      expect(SkipAllowance.isWeakening(1, SkipAllowance.none), isFalse);
      expect(
        SkipAllowance.isWeakening(SkipAllowance.unlimited, 5),
        isFalse,
      );
      expect(
        SkipAllowance.isWeakening(SkipAllowance.unlimited, SkipAllowance.none),
        isFalse,
      );
    });

    test('lasciare il valore invariato non è un indebolimento', () {
      for (final v in SkipAllowance.options) {
        expect(SkipAllowance.isWeakening(v, v), isFalse, reason: 'valore $v');
      }
    });

    test('le opzioni offerte sono ordinate dalla più severa alla più permissiva',
        () {
      for (var i = 0; i < SkipAllowance.options.length - 1; i++) {
        expect(
          SkipAllowance.isWeakening(
            SkipAllowance.options[i],
            SkipAllowance.options[i + 1],
          ),
          isTrue,
          reason: '${SkipAllowance.options[i]} → ${SkipAllowance.options[i + 1]}',
        );
      }
    });
  });
}

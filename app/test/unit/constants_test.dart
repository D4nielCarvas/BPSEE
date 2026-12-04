import 'package:flutter_test/flutter_test.dart';
import 'package:bpsee/core/constants.dart';

void main() {
  group('Variedade', () {
    test('tem 7 valores', () => expect(Variedade.values.length, 7));
    test('label da pera', () => expect(Variedade.pera.label, 'Laranja Pêra'));
    test('label do hamlin', () => expect(Variedade.hamlin.label, 'Hamlin'));
  });

  group('Modo', () {
    test('tem 3 valores', () => expect(Modo.values.length, 3));
    test('arvore nao e doenca', () => expect(Modo.arvore.isDoenca, isFalse));
    test('folha e doenca', () => expect(Modo.folha.isDoenca, isTrue));
    test('fruta e doenca', () => expect(Modo.fruta.isDoenca, isTrue));
  });
}

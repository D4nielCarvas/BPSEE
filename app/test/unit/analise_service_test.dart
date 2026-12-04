import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:bpsee/core/constants.dart';
import 'package:bpsee/features/analise/analise_service.dart';

File _dummyImage() {
  final dir = Directory.systemTemp.createTempSync('bpsee_svc_test_');
  final im = img.Image(width: 64, height: 64);
  img.fill(im, color: img.ColorRgb8(50, 120, 50));
  final f = File('${dir.path}/dummy.jpg')
    ..writeAsBytesSync(img.encodeJpg(im));
  return f;
}

void main() {
  final service = AnaliseService();

  group('AnaliseService.analisar (mock, sem modelo)', () {
    test('modo arvore retorna campos de arvore', () async {
      final r = await service.analisar(
          _dummyImage(), Modo.arvore, Variedade.pera);
      expect(r.modo, Modo.arvore);
      expect(r.mock, isTrue);
      expect(r.contagemFrutos, isNotNull);
      expect(r.estimativaFrutos, isNotNull);
      expect(r.maturacao, isNotNull);
      expect(r.saude, isNotNull);
      expect(r.doenca, isNull);
      expect(r.confianca, greaterThanOrEqualTo(0.70));
    });

    test('modo folha retorna diagnostico', () async {
      final r = await service.analisar(
          _dummyImage(), Modo.folha, Variedade.natal);
      expect(r.modo, Modo.folha);
      expect(r.mock, isTrue);
      expect(r.doenca, isNotNull);
      expect(r.contagemFrutos, isNull);
    });

    test('modo fruta retorna diagnostico', () async {
      final r = await service.analisar(
          _dummyImage(), Modo.fruta, Variedade.hamlin);
      expect(r.mock, isTrue);
      expect(r.doenca, isNotNull);
    });

    test('confianca entre 0.70 e 1.0', () async {
      final r = await service.analisar(
          _dummyImage(), Modo.arvore, Variedade.valencia);
      expect(r.confianca, inInclusiveRange(0.70, 1.0));
    });
  });
}

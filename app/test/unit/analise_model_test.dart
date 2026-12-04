import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:bpsee/core/constants.dart';
import 'package:bpsee/data/models/analise_model.dart';

void main() {
  group('AnaliseResult serialização', () {
    test('round-trip arvore', () {
      const r = AnaliseResult(
        modo: Modo.arvore,
        contagemFrutos: 20,
        estimativaFrutos: 24,
        maturacao: {
          Maturacao.verde: 8,
          Maturacao.maduro: 10,
          Maturacao.sobremaduro: 2,
        },
        saude: SaudeArvore.saudavel,
        confianca: 0.88,
        mock: true,
      );
      final json = r.toJson();
      final r2 = AnaliseResult.fromJson(json);
      expect(r2.modo, r.modo);
      expect(r2.contagemFrutos, r.contagemFrutos);
      expect(r2.estimativaFrutos, r.estimativaFrutos);
      expect(r2.saude, r.saude);
      expect(r2.confianca, r.confianca);
      expect(r2.mock, r.mock);
      expect(r2.maturacao![Maturacao.verde], 8);
    });

    test('round-trip doenca', () {
      const r = AnaliseResult(
        modo: Modo.folha,
        doenca: DiagnosticoDoenca.greening,
        confianca: 0.91,
        mock: true,
      );
      final r2 = AnaliseResult.fromJson(r.toJson());
      expect(r2.doenca, DiagnosticoDoenca.greening);
      expect(r2.contagemFrutos, isNull);
    });
  });

  group('AnaliseModel serialização', () {
    test('round-trip toMap/fromMap', () {
      final m = AnaliseModel(
        variedade: Variedade.natal,
        modo: Modo.folha,
        data: DateTime(2026, 11, 13, 10, 0),
        resultado: const AnaliseResult(
          modo: Modo.folha,
          doenca: DiagnosticoDoenca.saudavel,
          confianca: 0.75,
        ),
      );
      final m2 = AnaliseModel.fromMap(m.toMap());
      expect(m2.variedade, Variedade.natal);
      expect(m2.modo, Modo.folha);
      expect(jsonEncode(m2.resultado.toJson()),
          jsonEncode(m.resultado.toJson()));
    });
  });

  group('AnaliseSessionState', () {
    test('copyWith preserva campos nao alterados', () {
      const s = AnaliseSessionState(
        variedade: Variedade.pera,
        modo: Modo.arvore,
      );
      final s2 = s.copyWith(processing: true);
      expect(s2.variedade, Variedade.pera);
      expect(s2.modo, Modo.arvore);
      expect(s2.processing, isTrue);
    });
  });
}

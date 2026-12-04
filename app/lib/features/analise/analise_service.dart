import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image/image.dart' as img;

import '../../core/constants.dart';
import '../../data/models/analise_model.dart';

// Importacao condicional: tflite so disponivel em mobile (nao web)
import 'tflite_stub.dart'
    if (dart.library.ffi) 'tflite_real.dart' as tflite_impl;

/// Serviço de análise: gating por modo, inferência on-device (mobile) ou mock (web/sem modelo).
class AnaliseService {
  Future<AnaliseResult> analisar(
      File imageFile, Modo modo, Variedade variedade) async {
    if (kIsWeb) return _mock(imageFile, modo);

    try {
      return await tflite_impl.runInference(imageFile, modo);
    } catch (_) {
      return _mock(imageFile, modo);
    }
  }

  AnaliseResult _mock(File imageFile, Modo modo) {
    final rand = Random(
        (kIsWeb ? 42 : imageFile.lengthSync()) +
            DateTime.now().millisecondsSinceEpoch % 1000);
    final conf =
        double.parse((0.70 + rand.nextDouble() * 0.29).toStringAsFixed(2));

    if (modo.isDoenca) {
      return AnaliseResult(
        modo: modo,
        doenca: rand.nextDouble() < 0.5
            ? DiagnosticoDoenca.saudavel
            : DiagnosticoDoenca.greening,
        confianca: conf,
        mock: true,
      );
    }

    final contagem = 5 + rand.nextInt(30);
    final verde = (contagem * 0.4).round();
    final maduro = (contagem * 0.4).round();
    return AnaliseResult(
      modo: modo,
      contagemFrutos: contagem,
      maturacao: {
        Maturacao.verde: verde,
        Maturacao.maduro: maduro,
        Maturacao.sobremaduro: contagem - verde - maduro,
      },
      estimativaFrutos: (contagem * 1.2).round(),
      saude: rand.nextDouble() < 0.8
          ? SaudeArvore.saudavel
          : SaudeArvore.doente,
      confianca: conf,
      mock: true,
    );
  }
}

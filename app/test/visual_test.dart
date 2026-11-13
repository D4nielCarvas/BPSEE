import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:bpsee/core/constants.dart';
import 'package:bpsee/core/theme.dart';
import 'package:bpsee/data/database/database.dart';
import 'package:bpsee/data/models/analise_model.dart';
import 'package:bpsee/data/repositories/analise_repository.dart';
import 'package:bpsee/features/analise/analise_service.dart';
import 'package:bpsee/features/historico/historico_page.dart';
import 'package:bpsee/features/resultado/resultado_page.dart';
import 'package:bpsee/features/selecao/selecao_page.dart';
import 'package:bpsee/providers.dart';

void _setupView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

String _dummyImagePath() {
  final dir = Directory.systemTemp.createTempSync('bpsee_test_');
  final im = img.Image(width: 120, height: 160);
  img.fill(im, color: img.ColorRgb8(46, 125, 50));
  final path = '${dir.path}/dummy.png';
  File(path).writeAsBytesSync(img.encodePng(im));
  return path;
}

// --- Fakes ---

class _FakeService extends AnaliseService {
  @override
  Future<AnaliseResult> analisar(
      File imageFile, Modo modo, Variedade variedade) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    if (modo.isDoenca) {
      return const AnaliseResult(
        modo: Modo.folha,
        doenca: DiagnosticoDoenca.greening,
        confianca: 0.91,
        mock: true,
      );
    }
    return const AnaliseResult(
      modo: Modo.arvore,
      contagemFrutos: 24,
      maturacao: {
        Maturacao.verde: 9,
        Maturacao.maduro: 11,
        Maturacao.sobremaduro: 4,
      },
      estimativaFrutos: 29,
      saude: SaudeArvore.saudavel,
      confianca: 0.88,
      mock: true,
    );
  }
}

String _path = '';

class _SessaoArvore extends AnaliseSessionNotifier {
  @override
  AnaliseSessionState build() => AnaliseSessionState(
        variedade: Variedade.pera,
        modo: Modo.arvore,
        imagePath: _path,
      );
}

class _SessaoDoenca extends AnaliseSessionNotifier {
  @override
  AnaliseSessionState build() => AnaliseSessionState(
        variedade: Variedade.natal,
        modo: Modo.folha,
        imagePath: _path,
      );
}

class _FakeRepo extends AnaliseRepository {
  _FakeRepo() : super(AppDatabase());
  @override
  Future<List<AnaliseModel>> listar() async => [
        AnaliseModel(
          variedade: Variedade.pera,
          modo: Modo.arvore,
          data: DateTime(2026, 11, 13, 9, 30),
          resultado: const AnaliseResult(
            modo: Modo.arvore,
            contagemFrutos: 24,
            estimativaFrutos: 29,
            saude: SaudeArvore.saudavel,
            confianca: 0.88,
            mock: true,
          ),
        ),
        AnaliseModel(
          variedade: Variedade.natal,
          modo: Modo.folha,
          data: DateTime(2026, 11, 12, 16, 5),
          resultado: const AnaliseResult(
            modo: Modo.folha,
            doenca: DiagnosticoDoenca.greening,
            confianca: 0.91,
            mock: true,
          ),
        ),
      ];
}

void main() {
  testWidgets('selecao vazio', (tester) async {
    _setupView(tester);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(theme: appTheme, home: const SelecaoPage()),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(SelecaoPage),
        matchesGoldenFile('goldens/selecao_vazio.png'));
  });

  testWidgets('selecao preenchido', (tester) async {
    _setupView(tester);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(theme: appTheme, home: const SelecaoPage()),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    final container =
        ProviderScope.containerOf(tester.element(find.byType(SelecaoPage)));
    container.read(analiseSessionProvider.notifier).setVariedade(Variedade.pera);
    container.read(analiseSessionProvider.notifier).setModo(Modo.arvore);
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(SelecaoPage),
        matchesGoldenFile('goldens/selecao_preenchido.png'));
  });

  testWidgets('resultado arvore (mock)', (tester) async {
    _setupView(tester);
    _path = _dummyImagePath();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        analiseServiceProvider.overrideWithValue(_FakeService()),
        analiseSessionProvider.overrideWith(() => _SessaoArvore()),
      ],
      child: MaterialApp(theme: appTheme, home: const ResultadoPage()),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(ResultadoPage),
        matchesGoldenFile('goldens/resultado_arvore.png'));
  });

  testWidgets('resultado doenca (mock)', (tester) async {
    _setupView(tester);
    _path = _dummyImagePath();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        analiseServiceProvider.overrideWithValue(_FakeService()),
        analiseSessionProvider.overrideWith(() => _SessaoDoenca()),
      ],
      child: MaterialApp(theme: appTheme, home: const ResultadoPage()),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(ResultadoPage),
        matchesGoldenFile('goldens/resultado_doenca.png'));
  });

  testWidgets('historico (mock)', (tester) async {
    _setupView(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [analiseRepositoryProvider.overrideWithValue(_FakeRepo())],
      child: MaterialApp(theme: appTheme, home: const HistoricoPage()),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await expectLater(find.byType(HistoricoPage),
        matchesGoldenFile('goldens/historico.png'));
  });
}

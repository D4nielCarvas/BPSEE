import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

// ── carrega fontes Roboto dos artefatos do Flutter SDK ───────────────────────

Future<void> _loadFonts() async {
  const fontsDir = r'C:\src\flutter\bin\cache\artifacts\material_fonts';

  final weights = {
    'roboto-regular.ttf': FontWeight.w400,
    'roboto-medium.ttf': FontWeight.w500,
    'roboto-bold.ttf': FontWeight.w700,
    'roboto-light.ttf': FontWeight.w300,
    'roboto-thin.ttf': FontWeight.w100,
    'roboto-italic.ttf': FontWeight.w400,
  };

  final loader = FontLoader('Roboto');
  for (final entry in weights.entries) {
    final file = File('$fontsDir\\${entry.key}');
    if (file.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(Uint8List.fromList(file.readAsBytesSync()))),
      );
    }
  }
  await loader.load();
}

// ── helpers ──────────────────────────────────────────────────────────────────

const _out = 'goldens/fluxo';
const _w = 390.0;   // iPhone 14 lógico
const _h = 844.0;
const _dpr = 2.0;

void _setupView(WidgetTester t) {
  t.view.physicalSize = const Size(_w * _dpr, _h * _dpr);
  t.view.devicePixelRatio = _dpr;
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
  });
}

String _dummyPath() {
  final d = Directory.systemTemp.createTempSync('bpsee_fluxo_');
  final im = img.Image(width: 320, height: 240);
  img.fill(im, color: img.ColorRgb8(42, 100, 36));
  for (var i = 0; i < 8; i++) {
    final cx = 40 + (i % 4) * 70;
    final cy = 60 + (i ~/ 4) * 100;
    img.fillCircle(im,
        x: cx, y: cy, radius: 18,
        color: img.ColorRgb8(230 - i * 5, 110 + i * 5, 10));
  }
  final path = '${d.path}/laranjeira.png';
  File(path).writeAsBytesSync(img.encodePng(im));
  return path;
}

// ── fakes ────────────────────────────────────────────────────────────────────

class _SvcArvore extends AnaliseService {
  @override
  Future<AnaliseResult> analisar(File f, Modo m, Variedade v) async =>
      const AnaliseResult(
        modo: Modo.arvore,
        contagemFrutos: 24,
        maturacao: {Maturacao.verde: 9, Maturacao.maduro: 11, Maturacao.sobremaduro: 4},
        estimativaFrutos: 29,
        saude: SaudeArvore.saudavel,
        confianca: 0.88,
        mock: true,
      );
}

class _SvcDoenca extends AnaliseService {
  @override
  Future<AnaliseResult> analisar(File f, Modo m, Variedade v) async =>
      const AnaliseResult(
        modo: Modo.folha,
        doenca: DiagnosticoDoenca.greening,
        confianca: 0.91,
        mock: true,
      );
}

class _SessaoArvore extends AnaliseSessionNotifier {
  final String path;
  _SessaoArvore(this.path);
  @override
  AnaliseSessionState build() => AnaliseSessionState(
        variedade: Variedade.pera,
        modo: Modo.arvore,
        imagePath: path,
      );
}

class _SessaoDoenca extends AnaliseSessionNotifier {
  final String path;
  _SessaoDoenca(this.path);
  @override
  AnaliseSessionState build() => AnaliseSessionState(
        variedade: Variedade.natal,
        modo: Modo.folha,
        imagePath: path,
      );
}

class _Repo extends AnaliseRepository {
  _Repo() : super(AppDatabase());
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
              mock: true),
        ),
        AnaliseModel(
          variedade: Variedade.natal,
          modo: Modo.folha,
          data: DateTime(2026, 11, 12, 16, 5),
          resultado: const AnaliseResult(
              modo: Modo.folha,
              doenca: DiagnosticoDoenca.greening,
              confianca: 0.91,
              mock: true),
        ),
      ];
}

// ── setup global ─────────────────────────────────────────────────────────────

void main() {
  setUpAll(_loadFonts);

  final path = _dummyPath();

  // 01
  testWidgets('01_selecao_vazio', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(theme: appTheme, home: const SelecaoPage())));
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(SelecaoPage),
        matchesGoldenFile('$_out/01_selecao_vazio.png'));
  });

  // 02
  testWidgets('02_selecao_variedade', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(theme: appTheme, home: const SelecaoPage())));
    await t.pump(const Duration(milliseconds: 400));
    final c = ProviderScope.containerOf(t.element(find.byType(SelecaoPage)));
    c.read(analiseSessionProvider.notifier).setVariedade(Variedade.pera);
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(SelecaoPage),
        matchesGoldenFile('$_out/02_selecao_variedade.png'));
  });

  // 03
  testWidgets('03_selecao_modo_arvore', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(theme: appTheme, home: const SelecaoPage())));
    await t.pump(const Duration(milliseconds: 400));
    final c = ProviderScope.containerOf(t.element(find.byType(SelecaoPage)));
    c.read(analiseSessionProvider.notifier).setVariedade(Variedade.pera);
    c.read(analiseSessionProvider.notifier).setModo(Modo.arvore);
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(SelecaoPage),
        matchesGoldenFile('$_out/03_selecao_modo_arvore.png'));
  });

  // 04
  testWidgets('04_selecao_modo_folha', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(theme: appTheme, home: const SelecaoPage())));
    await t.pump(const Duration(milliseconds: 400));
    final c = ProviderScope.containerOf(t.element(find.byType(SelecaoPage)));
    c.read(analiseSessionProvider.notifier).setVariedade(Variedade.natal);
    c.read(analiseSessionProvider.notifier).setModo(Modo.folha);
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(SelecaoPage),
        matchesGoldenFile('$_out/04_selecao_modo_folha.png'));
  });

  // 05
  testWidgets('05_resultado_arvore', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
      overrides: [
        analiseServiceProvider.overrideWithValue(_SvcArvore()),
        analiseSessionProvider.overrideWith(() => _SessaoArvore(path)),
      ],
      child: MaterialApp(theme: appTheme, home: const ResultadoPage()),
    ));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(ResultadoPage),
        matchesGoldenFile('$_out/05_resultado_arvore.png'));
  });

  // 06
  testWidgets('06_resultado_doenca', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
      overrides: [
        analiseServiceProvider.overrideWithValue(_SvcDoenca()),
        analiseSessionProvider.overrideWith(() => _SessaoDoenca(path)),
      ],
      child: MaterialApp(theme: appTheme, home: const ResultadoPage()),
    ));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(ResultadoPage),
        matchesGoldenFile('$_out/06_resultado_doenca.png'));
  });

  // 07
  testWidgets('07_historico', (t) async {
    _setupView(t);
    await t.pumpWidget(ProviderScope(
      overrides: [analiseRepositoryProvider.overrideWithValue(_Repo())],
      child: MaterialApp(theme: appTheme, home: const HistoricoPage()),
    ));
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(HistoricoPage),
        matchesGoldenFile('$_out/07_historico.png'));
  });
}

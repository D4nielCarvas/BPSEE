import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bpsee/core/constants.dart';
import 'package:bpsee/core/theme.dart';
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

void main() {
  testWidgets('selecao vazio', (tester) async {
    _setupView(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: appTheme, home: const SelecaoPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(SelecaoPage),
      matchesGoldenFile('goldens/selecao_vazio.png'),
    );
  });

  testWidgets('selecao preenchido', (tester) async {
    _setupView(tester);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: appTheme, home: const SelecaoPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SelecaoPage)),
    );
    container
        .read(analiseSessionProvider.notifier)
        .setVariedade(Variedade.pera);
    container.read(analiseSessionProvider.notifier).setModo(Modo.arvore);
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(SelecaoPage),
      matchesGoldenFile('goldens/selecao_preenchido.png'),
    );
  });
}

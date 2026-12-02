import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecox_iskey/core/router/app_routes.dart';
import 'package:pecox_iskey/features/auth/presentation/p00_splash_screen.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget app() => MaterialApp(
    home: const P00SplashScreen(),
    routes: {
      AppRoutes.onboarding: (_) => const Scaffold(body: Text('Bienvenida')),
    },
  );

  testWidgets('Revela la marca y abre la bienvenida automáticamente', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app());
    final title = find.text('PECOX');
    final reveal = find.ancestor(of: title, matching: find.byType(Opacity));
    expect(tester.widget<Opacity>(reveal).opacity, 0);

    await tester.pump(const Duration(milliseconds: 1600));
    expect(tester.widget<Opacity>(reveal).opacity, 1);
    expect(find.byType(P00SplashScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 3399));
    expect(find.byType(P00SplashScreen), findsOneWidget);
    expect(find.text('Bienvenida'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenida'), findsOneWidget);
    expect(find.byType(P00SplashScreen), findsNothing);
  });

  testWidgets('Respeta la preferencia de movimiento reducido', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(app());
    final title = find.text('PECOX');
    expect(title, findsOneWidget);
    expect(
      find.ancestor(of: title, matching: find.byType(Opacity)),
      findsNothing,
    );

    await tester.pump(const Duration(milliseconds: 4999));
    expect(find.byType(P00SplashScreen), findsOneWidget);
    expect(find.text('Bienvenida'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenida'), findsOneWidget);
  });
}

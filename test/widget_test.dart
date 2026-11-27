import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecox_iskey/app.dart';
import 'package:pecox_iskey/core/router/app_routes.dart';
import 'package:pecox_iskey/core/state/pecox_state.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    PecoxController.instance.logout();
    // Mock de autenticación exclusivo para tests unitarios con claves ficticias
    PecoxController.instance.testAuthOverride = (email, pass) async {
      if (email == 'luis@pecox.app' && pass == 'MockCitizenPass1') {
        return {
          'access_token': 'mock-jwt-citizen',
          'user': {
            'id': '00000000-0000-0000-0000-000000000001',
            'full_name': 'Luis Gamboa',
            'email': 'luis@pecox.app',
            'dni': '12345678',
            'role': 'ciudadano',
            'area': 'ninguna',
            'points_balance': 200,
            'streak_days': 4,
            'bottles_count': 24,
          },
        };
      }
      if (email == 'diego@pecox.app' && pass == 'MockAdminPass1') {
        return {
          'access_token': 'mock-jwt-admin',
          'user': {
            'id': '00000000-0000-0000-0000-000000000004',
            'full_name': 'Diego Paredes',
            'email': 'diego@pecox.app',
            'dni': '45678901',
            'role': 'admin_ti',
            'area': 'ti',
            'points_balance': 0,
            'streak_days': 0,
            'bottles_count': 0,
          },
        };
      }
      return const {'_unauthorized': true};
    };
  });

  tearDown(() {
    PecoxController.instance.testAuthOverride = null;
  });

  testWidgets('Login starts empty (no exposed accounts) and logs in Citizen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const PecoxApp(initialRoute: AppRoutes.p01Login),
    );

    expect(find.text('Diego · Admin TI'), findsNothing);
    expect(find.text('luis@pecox.app'), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'luis@pecox.app');
    await tester.enterText(fields.at(1), 'MockCitizenPass1');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Luis'), findsOneWidget);
    expect(find.text('ACCIONES RÁPIDAS'), findsOneWidget);
  });

  testWidgets('Admin TI credentials route to SGC Center (Hola, Diego Paredes)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const PecoxApp(initialRoute: AppRoutes.p01Login),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'diego@pecox.app');
    await tester.enterText(fields.at(1), 'MockAdminPass1');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Diego Paredes'), findsOneWidget);
    expect(find.text('ADMIN TI'), findsOneWidget);
  });

  testWidgets('Wrong password routes to Login Error screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const PecoxApp(initialRoute: AppRoutes.p01Login),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'diego@pecox.app');
    await tester.enterText(fields.at(1), 'clave_incorrecta');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Verifica tus datos'), findsOneWidget);
  });

  testWidgets('Unauthenticated route guard redirects private routes to Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const PecoxApp(initialRoute: AppRoutes.p09Home),
    );
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión para continuar'), findsOneWidget);
  });

  testWidgets('Reactive state updates points on QR claim and redemption', (
    WidgetTester tester,
  ) async {
    final controller = PecoxController.instance;
    final startPoints = controller.pointsBalance;

    final claimed = controller.claimTicket('PCX-TEST01');
    expect(claimed, isTrue);
    expect(controller.pointsBalance, startPoints + 50);

    // Duplicate claim of the same code must fail (Regla de Honestidad)
    expect(controller.claimTicket('PCX-TEST01'), isFalse);

    controller.selectReward(title: 'Detergente Multiusos', cost: 80);
    expect(controller.confirmSelectedRedemption(), isTrue);
    expect(controller.pointsBalance, startPoints + 50 - 80);
  });
}

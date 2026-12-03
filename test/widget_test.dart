import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viajes_management_app/main.dart';

void main() {
  testWidgets('Full login, flights list, users directory, and profile flow',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final mockClient = MockClient((request) async {
      if (request.url.path == '/health') {
        return http.Response(
          jsonEncode({
            'status': 'UP',
            'name': 'users-management',
            'version': '2.1.5',
          }),
          200,
        );
      }

      if (request.url.path == '/api/auth/login' && request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'accessToken': 'jwt-admin-token',
            'tokenType': 'Bearer',
            'expiresIn': 3600,
            'userId': '00000000-0000-0000-0000-000000000001',
            'name': 'Administrador',
            'email': 'admin@example.com',
            'role': 'ADMIN',
          }),
          200,
        );
      }

      if (request.url.path == '/api/vuelos' && request.method == 'GET') {
        return http.Response(
          jsonEncode([
            {
              'id': '001',
              'fechaCompra': '2026-11-06 10:00:00',
              'fechaSalida': '2026-11-10 08:30:00',
              'fechaLlegada': '2026-11-10 10:45:00',
              'agenciaViajes': 'Despegar',
              'aerolinea': 'Avianca',
              'numero': 'AV8520',
              'estado': 'CONFIRMADO',
              'valor': 450000.0,
              'cliente': 'Juan Perez',
              'puesto': '12A',
              'avion': 'Airbus A320',
              'aereopuertoSalida': 'El Dorado (BOG)',
              'aereopuertoLlegada': 'Rafael Núñez (CTG)',
              'piloto': 'Capitán Carlos Ramírez',
              'usuarioId': '00000000-0000-0000-0000-000000000001',
            }
          ]),
          200,
        );
      }

      if (request.url.path == '/api/users' && request.method == 'GET') {
        return http.Response(
          jsonEncode([
            {
              'id': '00000000-0000-0000-0000-000000000001',
              'name': 'Administrador',
              'email': 'admin@example.com',
              'role': 'ADMIN',
              'status': 'ACTIVE',
            },
            {
              'id': 'usr-002',
              'name': 'Maria Pending',
              'email': 'maria@example.com',
              'role': 'MEMBER',
              'status': 'PENDING',
            }
          ]),
          200,
        );
      }

      return http.Response('{}', 404);
    });

    await tester.pumpWidget(ViajesApp(httpClient: mockClient));
    await tester.pumpAndSettle();

    expect(find.text('AeroViajes'), findsOneWidget);
    expect(find.text('API en línea (v2.1.5)'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'admin@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Admin1234!',
    );

    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    // HomeScreen - Vuelos tab
    expect(find.text('Gestión de Vuelos'), findsOneWidget);
    expect(find.text('Avianca • AV8520'), findsOneWidget);
    expect(find.text('BOG'), findsOneWidget);
    expect(find.text('CTG'), findsOneWidget);

    // Switch to Usuarios tab
    await tester.tap(find.text('Usuarios'));
    await tester.pumpAndSettle();
    expect(find.text('Directorio de Usuarios'), findsOneWidget);
    expect(find.text('Maria Pending'), findsOneWidget);
    expect(find.text('Activar'), findsOneWidget);

    // Switch to Perfil tab
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Mi Cuenta y Sistema'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Cerrar sesión'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });
}

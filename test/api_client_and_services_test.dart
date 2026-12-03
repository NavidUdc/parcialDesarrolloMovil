import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viajes_management_app/core/network/api_client.dart';
import 'package:viajes_management_app/core/network/api_exception.dart';
import 'package:viajes_management_app/core/utils/formatters.dart';
import 'package:viajes_management_app/core/utils/validators.dart';
import 'package:viajes_management_app/data/models/user_enums.dart';
import 'package:viajes_management_app/data/models/user_model.dart';
import 'package:viajes_management_app/data/models/vuelo_model.dart';
import 'package:viajes_management_app/data/services/auth_service.dart';
import 'package:viajes_management_app/data/services/health_service.dart';
import 'package:viajes_management_app/data/services/user_service.dart';
import 'package:viajes_management_app/data/services/vuelo_service.dart';

void main() {
  group('AppFormatters & AppValidators', () {
    test('airportCode extracts code in parentheses or first 3 chars', () {
      expect(
        AppFormatters.airportCode('Aeropuerto Internacional El Dorado (BOG)'),
        'BOG',
      );
      expect(AppFormatters.airportCode('Olaya Herrera'), 'OLA');
      expect(AppFormatters.airportCode(''), '---');
    });

    test('validators enforce backend constraints', () {
      expect(AppValidators.email('bad-email'), isNotNull);
      expect(AppValidators.email('admin@example.com'), isNull);
      expect(AppValidators.password('1234567'), isNotNull);
      expect(AppValidators.password('Admin1234!'), isNull);
      expect(AppValidators.password('', isOptional: true), isNull);
      expect(AppValidators.minLength('ab', 3, 'Nombre'), isNotNull);
      expect(AppValidators.nonNegativeDouble('-5', 'Valor'), isNotNull);
      expect(AppValidators.nonNegativeDouble('450000', 'Valor'), isNull);
    });
  });

  group('Services & ApiClient', () {
    test('AuthService.login parses LoginRestResponse', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/auth/login');
        expect(request.method, 'POST');
        return http.Response(
          jsonEncode({
            'accessToken': 'jwt-token-123',
            'tokenType': 'Bearer',
            'expiresIn': 3600,
            'userId': '00000000-0000-0000-0000-000000000001',
            'name': 'Administrador',
            'email': 'admin@example.com',
            'role': 'ADMIN',
          }),
          200,
        );
      });

      final service = AuthService(ApiClient(httpClient: client));
      final session = await service.login(
        email: 'admin@example.com',
        password: 'Password123!',
      );

      expect(session.accessToken, 'jwt-token-123');
      expect(session.role, UserRole.admin);
      expect(session.canManageUsers, isTrue);
    });

    test('UserService sends Bearer token and handles 401 ApiErrorResponse',
        () async {
      final client = MockClient((request) async {
        if (request.headers['Authorization'] != 'Bearer valid-jwt') {
          return http.Response(
            jsonEncode({
              'status': 401,
              'message': 'Autenticacion requerida o token invalido.',
            }),
            401,
          );
        }
        return http.Response(
          jsonEncode([
            {
              'id': 'usr-001',
              'name': 'Ana Gómez',
              'email': 'ana@example.com',
              'role': 'REVIEWER',
              'status': 'ACTIVE',
            }
          ]),
          200,
        );
      });

      final unauthService = UserService(ApiClient(httpClient: client));
      await expectLater(
        unauthService.getAll(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isUnauthorized, 'isUnauthorized', isTrue)
              .having(
                (e) => e.message,
                'message',
                'Autenticacion requerida o token invalido.',
              ),
        ),
      );

      final authService = UserService(
        ApiClient(httpClient: client, tokenProvider: () => 'valid-jwt'),
      );
      final users = await authService.getAll();
      expect(users, hasLength(1));
      expect(users.first.role, UserRole.reviewer);
      expect(users.first.status, UserStatus.active);
    });

    test('VueloService handles CRUD and usuarioId query', () async {
      final sampleVuelo = {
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
        'usuarioId': 'usr-001',
      };

      final client = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/api/vuelos') {
          return http.Response(jsonEncode([sampleVuelo]), 200);
        }
        if (request.method == 'POST' && request.url.path == '/api/vuelos') {
          return http.Response(jsonEncode(sampleVuelo), 201);
        }
        if (request.method == 'DELETE' &&
            request.url.path == '/api/vuelos/001') {
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final service = VueloService(ApiClient(httpClient: client));
      final list = await service.getAll();
      expect(list, hasLength(1));
      expect(list.first.numero, 'AV8520');

      final created = await service.create(
        const VueloPayload(
          fechaCompra: '2026-11-06 10:00:00',
          fechaSalida: '2026-11-10 08:30:00',
          fechaLlegada: '2026-11-10 10:45:00',
          agenciaViajes: 'Despegar',
          aerolinea: 'Avianca',
          numero: 'AV8520',
          estado: 'CONFIRMADO',
          valor: 450000.0,
          cliente: 'Juan Perez',
          puesto: '12A',
          avion: 'Airbus A320',
          aereopuertoSalida: 'El Dorado (BOG)',
          aereopuertoLlegada: 'Rafael Núñez (CTG)',
          piloto: 'Capitán Carlos Ramírez',
          usuarioId: 'usr-001',
        ),
      );
      expect(created.id, '001');

      await service.delete('001');
    });

    test('HealthService parses /health response and CreateUserRequest serializes',
        () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': 'UP',
            'name': 'users-management',
            'version': '2.1.5',
          }),
          200,
        );
      });

      final health = await HealthService(ApiClient(httpClient: client))
          .checkHealth();
      expect(health.isUp, isTrue);
      expect(health.version, '2.1.5');

      const req = CreateUserRequest(
        id: 'u-1',
        name: 'Navid',
        email: 'navid@example.com',
        password: 'Password123',
        role: UserRole.member,
      );
      expect(req.toJson()['role'], 'MEMBER');
    });
  });
}

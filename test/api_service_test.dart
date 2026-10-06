import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_login_page/api/api_service.dart';
import 'package:http_login_page/model/login_model.dart';

Dio fakeDio(int status, Map<String, dynamic> body) {
  final dio = Dio();
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      handler.resolve(Response(
        requestOptions: options,
        statusCode: status,
        data: body,
      ));
    },
  ));
  return dio;
}

void main() {
  final loginRequest =
  LoginRequestModel(email: 'eve.holt@reqres.in', password: 'cityslicka');
  final registerRequest =
  RegisterRequestModel(email: 'eve.holt@reqres.in', password: 'pistol');

  group('login', () {
    test('returns token on 200', () async {
      final api = APIService(dio: fakeDio(200, {'token': 'abc123'}));
      final result = await api.login(loginRequest);
      expect(result.token, 'abc123');
      expect(result.error, isEmpty);
    });

    test('returns error message on 400', () async {
      final api = APIService(dio: fakeDio(400, {'error': 'user not found'}));
      final result = await api.login(loginRequest);
      expect(result.token, isEmpty);
      expect(result.error, 'user not found');
    });

    test('throws on unexpected status', () async {
      final api = APIService(dio: fakeDio(500, {}));
      expect(() => api.login(loginRequest), throwsException);
    });
  });

  group('register', () {
    test('returns token on 200', () async {
      final api = APIService(dio: fakeDio(200, {'id': 4, 'token': 'abc123'}));
      final result = await api.register(registerRequest);
      expect(result.token, 'abc123');
      expect(result.error, isEmpty);
    });

    test('returns error message on 400', () async {
      final api = APIService(
        dio: fakeDio(400, {
          'error': 'Note: Only defined users succeed registration',
        }),
      );
      final result = await api.register(registerRequest);
      expect(result.token, isEmpty);
      expect(result.error, 'Note: Only defined users succeed registration');
    });

    test('throws on unexpected status', () async {
      final api = APIService(dio: fakeDio(500, {}));
      expect(() => api.register(registerRequest), throwsException);
    });
  });
}
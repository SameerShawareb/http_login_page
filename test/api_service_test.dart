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
  final request = LoginRequestModel(email: 'eve.holt@reqres.in', password: 'cityslicka');

  test('returns token on 200', () async {
    final api = APIService(dio: fakeDio(200, {'token': 'abc123'}));
    final result = await api.login(request);
    expect(result.token, 'abc123');
    expect(result.error, isEmpty);
  });

  test('returns error message on 400', () async {
    final api = APIService(dio: fakeDio(400, {'error': 'user not found'}));
    final result = await api.login(request);
    expect(result.token, isEmpty);
    expect(result.error, 'user not found');
  });

  test('throws on unexpected status', () async {
    final api = APIService(dio: fakeDio(500, {}));
    expect(() => api.login(request), throwsException);
  });
}
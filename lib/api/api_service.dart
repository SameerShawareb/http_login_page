//import 'package:http/http.dart' as http;
//import 'dart:convert';
//import '../model/login_model.dart';
//
//class APIService {
//  Future<LoginResponseModel> login(LoginRequestModel requestModel) async{
//    String url = 'https://reqres.in/api/login';
//    final response = await http.post(Uri.parse(url), body: requestModel.toJson());
//    if (response.statusCode == 200 || response.statusCode == 400) {
//      return LoginResponseModel.fromJson(json.decode(response.body));
//    } else {
//      throw Exception('Failed to login');
//    }
// }
//}

import 'package:dio/dio.dart';
import '../model/login_model.dart';

class APIService {
  final Dio _dio;

  APIService({Dio? dio}) : _dio = dio ?? Dio();

  Future<LoginResponseModel> login(LoginRequestModel requestModel) async {
    const url = 'https://reqres.in/api/login';
    final response = await _dio.post(
      url,
      data: requestModel.toJson(),
      options: Options(
        validateStatus: (status) => status == 200 || status == 400,
      ),
    );
    if (response.statusCode == 200 || response.statusCode == 400) {
      return LoginResponseModel.fromJson(response.data);
    } else {
      throw Exception('Failed to login');
    }
  }

  Future<LoginResponseModel> register(RegisterRequestModel requestModel) async {
    const url = 'https://reqres.in/api/register';
    final response = await _dio.post(
      url,
      data: requestModel.toJson(),
      options: Options(
        validateStatus: (status) => status == 200 || status == 400,
      ),
    );
    if (response.statusCode == 200 || response.statusCode == 400) {
      return LoginResponseModel.fromJson(response.data);
    } else {
      throw Exception('Failed to register');
    }
  }
}
import 'package:flutter_test/flutter_test.dart';
import 'package:http_login_page/model/login_model.dart';

void main() {
  test('toJson trims whitespace', () {
    final model = LoginRequestModel(email: ' a@b.com ', password: ' pass ');
    expect(model.toJson(), {'email': 'a@b.com', 'password': 'pass'});
  });

  test('fromJson defaults missing fields to empty strings', () {
    final model = LoginResponseModel.fromJson({});
    expect(model.token, '');
    expect(model.error, '');
  });
}
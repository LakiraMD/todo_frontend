import 'api_service.dart';

class AuthApi {
  static Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/register',
      {
        "name": name,
        "email": email,
        "password": password,
      },
    );

    return response['token'];
  }

  static Future<String> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      '/auth/login',
      {
        "email": email,
        "password": password,
      },
    );

    return response['token'];
  }
}

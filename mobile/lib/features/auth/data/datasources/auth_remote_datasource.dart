import '../../../../core/network/api_client.dart';
import '../models/auth_response_model.dart';

class AuthRemoteDataSource {
  final _client = ApiClient.instance;

  Future<AuthResponseModel> login(String email, String password) async {
    final res = await _client.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<AuthResponseModel> register(
    String name,
    String email,
    String password,
  ) async {
    final res = await _client.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(res['data'] as Map<String, dynamic>);
  }
}

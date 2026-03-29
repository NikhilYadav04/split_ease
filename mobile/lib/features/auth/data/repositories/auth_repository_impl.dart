import '../../../../core/network/auth_service.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final _dataSource = AuthRemoteDataSource();

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await _dataSource.login(email, password);
    await AuthService.instance.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await AuthService.instance.saveUser(response.user.toJson());
    return response.user;
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    final response = await _dataSource.register(name, email, password);
    await AuthService.instance.saveTokens(
      accessToken: response.accessToken,
      refreshToken: response.refreshToken,
    );
    await AuthService.instance.saveUser(response.user.toJson());
    return response.user;
  }
}

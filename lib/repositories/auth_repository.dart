import '../data/database_helper.dart';
import '../models/app_user.dart';

abstract class AuthRepository {
  Future<AppUser?> getUserByEmail(String email);
  Future<int> createUser(AppUser user);
  Future<int> updateUser(AppUser user);
}

class SqliteAuthRepository implements AuthRepository {
  final DatabaseHelper _dbHelper;

  SqliteAuthRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  @override
  Future<AppUser?> getUserByEmail(String email) {
    return _dbHelper.getUserByEmail(email);
  }

  @override
  Future<int> createUser(AppUser user) {
    return _dbHelper.insertUser(user);
  }

  @override
  Future<int> updateUser(AppUser user) {
    return _dbHelper.updateUser(user);
  }
}
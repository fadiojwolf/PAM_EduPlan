import '../models/user.dart';
import 'result.dart';

/// Контракт: кто я? На сервере — GET /me.
abstract class UserRepository {
  Future<Result<User>> fetchMe();
}

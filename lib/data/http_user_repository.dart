import 'dart:convert';

import '../models/user.dart';
import 'api_client.dart';
import 'result.dart';
import 'user_repository.dart';

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<User>> fetchMe() => _api.call(
        method: 'GET',
        path: '/me',
        okStatuses: {200},
        parse: (body) => User.fromJson(jsonDecode(body) as Map<String, dynamic>),
      );
}

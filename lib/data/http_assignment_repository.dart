import 'dart:convert';

import '../models/assignment.dart';
import 'api_client.dart';
import 'assignment_repository.dart';
import 'result.dart';

/// Вторая реализация интерфейса L4: тот же контракт, но по сети.
class HttpAssignmentRepository implements AssignmentRepository {
  HttpAssignmentRepository(this._api);

  final ApiClient _api;

  Assignment _one(String body) =>
      Assignment.fromJson(jsonDecode(body) as Map<String, dynamic>);

  @override
  Future<Result<List<Assignment>>> fetchAll({
    int page = 1,
    int limit = 20,
    String? search,
  }) =>
      _api.call(
        method: 'GET',
        path: '/assignments',
        query: {
          'page': '$page',
          'limit': '$limit',
          if (search != null && search.isNotEmpty) 'search': search,
        },
        okStatuses: {200},
        parse: (body) {
          final data = jsonDecode(body) as Map<String, dynamic>; // конверт!
          return (data['items'] as List)
              .map((e) => Assignment.fromJson(e as Map<String, dynamic>))
              .toList();
        },
      );

  @override
  Future<Result<Assignment>> fetchById(int id) => _api.call(
        method: 'GET',
        path: '/assignments/$id',
        okStatuses: {200},
        parse: _one,
      );

  @override
  Future<Result<Assignment>> create(Assignment assignment) => _api.call(
        method: 'POST',
        path: '/assignments',
        body: assignment.toJson(),
        okStatuses: {201}, // id даёт сервер
        parse: _one,
      );

  @override
  Future<Result<Assignment>> update(Assignment assignment) => _api.call(
        method: 'PUT',
        path: '/assignments/${assignment.id}',
        body: assignment.toJson(),
        okStatuses: {200},
        parse: _one,
      );

  @override
  Future<Result<void>> delete(int id) => _api.call<void>(
        method: 'DELETE',
        path: '/assignments/$id',
        okStatuses: {200, 204},
        parse: (_) {}, // 204: тело пустое — jsonDecode на нём НЕ вызываем
      );
}

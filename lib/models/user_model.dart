import 'package:flutter/foundation.dart';

import '../data/result.dart';
import '../data/user_repository.dart';
import 'user.dart';

/// Состояние профиля: триада loading / data / error (C8).
class UserModel extends ChangeNotifier {
  UserModel(this._repository);

  final UserRepository _repository;

  bool _loading = false;
  String? _error;
  User? _user;

  bool get isLoading => _loading;
  String? get error => _error;
  User? get user => _user;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    switch (await _repository.fetchMe()) {
      case Ok(:final value):
        _user = value;
      case Err(:final msg):
        _error = msg;
    }

    _loading = false;
    notifyListeners();
  }
}

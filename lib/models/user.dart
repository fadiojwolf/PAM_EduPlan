/// Профиль пользователя: то, что сервер отдаёт на GET /me.
class User {
  final int id;
  final String email;
  final String name;

  const User({required this.id, required this.email, required this.name});

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] as int,
        email: j['email'] as String,
        name: j['name'] as String,
      );

  /// Инициалы для аватара: первые буквы первых двух слов имени.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((w) => w.substring(0, 1).toUpperCase());
    final result = letters.join();
    return result.isEmpty ? '?' : result;
  }
}

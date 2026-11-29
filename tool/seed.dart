// Заливает расписание и задания из L2–L4 в НАСТОЯЩУЮ базу сервера.
//   dart run tool/seed.dart <email> <пароль>  [--base http://localhost:8080] [--bulk]
// --bulk добавляет ещё 25 тестовых заданий — чтобы увидеть пагинацию (>20).
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const courses = <Map<String, Object>>[
  {'old': 1, 'name': 'PAM', 'teacher': 'asist. univ. Leah Arcadie', 'room': '215', 'weekday': 1, 'startTime': '09:45'},
  {'old': 2, 'name': 'lab. IP', 'teacher': 'asist. univ. Seniușin Anton', 'room': '215', 'weekday': 1, 'startTime': '11:30'},
  {'old': 3, 'name': 'ASR · нечётная неделя', 'teacher': 'conf. univ., dr. Moraru Victor', 'room': '312', 'weekday': 1, 'startTime': '13:30'},
  {'old': 4, 'name': 'c. Administrarea si securitatea retelelor · чётная неделя', 'teacher': 'conf. univ., dr. Moraru Victor', 'room': '401', 'weekday': 1, 'startTime': '13:30'},
  {'old': 5, 'name': 'CC', 'teacher': 'asist. univ. Kapusteanschi Maxim', 'room': '114', 'weekday': 1, 'startTime': '15:15'},
  {'old': 6, 'name': 'c. PAM', 'teacher': 'asist. univ. Antohi Ionel', 'room': '604', 'weekday': 2, 'startTime': '13:30'},
  {'old': 7, 'name': 'c. Cloud Computing', 'teacher': 'conf. univ., dr. hab. Șișianu Sergiu', 'room': '401', 'weekday': 2, 'startTime': '15:15'},
  {'old': 8, 'name': 'TH', 'teacher': 'asist. univ. Seniușin Anton', 'room': '215', 'weekday': 2, 'startTime': '17:00'},
  {'old': 9, 'name': 'TTGE', 'teacher': 'asist. univ. Spatari Andrei', 'room': '215', 'weekday': 3, 'startTime': '17:00'},
  {'old': 10, 'name': 'c. Tehnici și tehnologii de guvernare electronică', 'teacher': 'lect. univ. Croitor Elena', 'room': '101', 'weekday': 3, 'startTime': '18:45'},
  {'old': 11, 'name': 'c. Administrarea si securitatea retelelor', 'teacher': 'conf. univ., dr. Moraru Victor', 'room': '401', 'weekday': 4, 'startTime': '13:30'},
  {'old': 12, 'name': 'c. Ingineria programării', 'teacher': 'conf. univ., dr. Cărbune Viorel', 'room': '401', 'weekday': 4, 'startTime': '15:15'},
  {'old': 13, 'name': 'lab. ASR', 'teacher': 'asist. univ. Seniușin Anton', 'room': '114', 'weekday': 4, 'startTime': '17:00'},
  {'old': 14, 'name': 'c. Testare Hardware', 'teacher': 'conf. univ., dr. Sudacevschi Viorica', 'room': '401', 'weekday': 5, 'startTime': '11:30'},
  {'old': 15, 'name': 'c. Proiectarea sistemelor încorporate', 'teacher': 'conf. univ., dr. Calmîcov Igor', 'room': '310', 'weekday': 5, 'startTime': '13:30'},
  {'old': 16, 'name': 'lab. PSÎ', 'teacher': 'conf. univ., dr. Calmîcov Igor', 'room': '215', 'weekday': 5, 'startTime': '15:15'},
];

const assignments = <Map<String, Object>>[
  {'course': 1, 'title': 'Лабораторная №2: статический UI приложения', 'deadline': '2026-10-24T00:00:00.000', 'status': 'in_progress', 'priority': 'high'},
  {'course': 2, 'title': 'Отчёт по лабораторной: UML-диаграммы проекта', 'deadline': '2026-10-21T00:00:00.000', 'status': 'todo', 'priority': 'high'},
  {'course': 13, 'title': 'Отчёт: настройка OSPF и маршрутизации', 'deadline': '2026-10-28T00:00:00.000', 'status': 'todo', 'priority': 'medium'},
  {'course': 5, 'title': 'Лабораторная: контейнеризация приложения в Docker', 'deadline': '2026-11-02T00:00:00.000', 'status': 'in_progress', 'priority': 'high'},
  {'course': 8, 'title': 'Реферат: методы тестирования аппаратуры', 'deadline': '2026-10-19T00:00:00.000', 'status': 'done', 'priority': 'medium'},
  {'course': 9, 'title': 'Эссе: электронное управление в Молдове', 'deadline': '2026-11-05T00:00:00.000', 'status': 'todo', 'priority': 'medium'},
  {'course': 16, 'title': 'Лабораторная: работа с GPIO микроконтроллера', 'deadline': '2026-10-23T00:00:00.000', 'status': 'todo', 'priority': 'low'},
  {'course': 12, 'title': 'Эссе: сравнение моделей жизненного цикла ПО', 'deadline': '2026-11-10T00:00:00.000', 'status': 'done', 'priority': 'low'},
];

Future<void> main(List<String> args) async {
  final positional = <String>[];
  var name = 'Zgurski Dmitri';
  var base = 'http://localhost:8080';
  var bulk = false;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--name':
        name = args[++i];
      case '--base':
        base = args[++i];
      case '--bulk':
        bulk = true;
      default:
        positional.add(args[i]);
    }
  }
  if (positional.length < 2) {
    stderr.writeln('Использование: dart run tool/seed.dart <email> <пароль> [--name ИМЯ] [--base URL] [--bulk]');
    exit(64);
  }

  final token = await _auth(base, positional[0], positional[1], name);
  final headers = {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  final probe = await http.get(Uri.parse('$base/courses?limit=1'), headers: headers);
  _check(probe, 200, 'GET /courses');
  final total = (jsonDecode(probe.body) as Map<String, dynamic>)['total'] as int;

  if (total == 0) {
    final idMap = <int, int>{}; // старый id → настоящий id сервера
    for (final c in courses) {
      final body = {...c}..remove('old');
      final res = await http.post(Uri.parse('$base/courses'), headers: headers, body: jsonEncode(body));
      _check(res, 201, 'POST /courses (${c['name']})');
      idMap[c['old'] as int] = (jsonDecode(res.body) as Map<String, dynamic>)['id'] as int;
    }
    for (final a in assignments) {
      final body = {...a}..remove('course');
      body['courseId'] = idMap[a['course'] as int]!;
      final res = await http.post(Uri.parse('$base/assignments'), headers: headers, body: jsonEncode(body));
      _check(res, 201, 'POST /assignments (${a['title']})');
    }
    print('Залито: ${courses.length} курсов, ${assignments.length} заданий.');
  } else {
    print('В базе уже есть курсы ($total) — основные данные пропускаю.');
  }

  if (bulk) {
    final list = await http.get(Uri.parse('$base/courses?limit=1'), headers: headers);
    final first = ((jsonDecode(list.body) as Map<String, dynamic>)['items'] as List).first as Map<String, dynamic>;
    for (var i = 1; i <= 25; i++) {
      final deadline = DateTime(2026, 11, 1).add(Duration(days: i)).toIso8601String();
      final res = await http.post(
        Uri.parse('$base/assignments'),
        headers: headers,
        body: jsonEncode({
          'courseId': first['id'],
          'title': 'Тестовое задание №$i',
          'deadline': deadline,
          'status': 'todo',
          'priority': 'low',
        }),
      );
      _check(res, 201, 'POST /assignments (bulk $i)');
    }
    print('Добавлено 25 тестовых заданий для проверки пагинации.');
  }
}

Future<String> _auth(String base, String email, String password, String name) async {
  var res = await http.post(
    Uri.parse('$base/auth/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password, 'name': name}),
  );
  if (res.statusCode == 409) {
    res = await http.post(
      Uri.parse('$base/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
  }
  _check(res, res.statusCode == 201 ? 201 : 200, 'auth');
  return (jsonDecode(res.body) as Map<String, dynamic>)['token'] as String;
}

void _check(http.Response res, int expected, String what) {
  if (res.statusCode != expected) {
    stderr.writeln('Ошибка: $what → ${res.statusCode}\n${res.body}');
    exit(1);
  }
}

// Демо-данные для сервера на бесплатном хостинге.
//
// На бесплатных тарифах диск временный: после засыпания или перезапуска
// app.db создаётся заново пустым. Если задана переменная DEMO_SEED=1, то на
// пустой базе при старте создаётся демо-аккаунт с расписанием и заданиями,
// так что приложению всегда есть с чем работать.
//   DEMO_SEED=1   — демо-аккаунт, 16 пар и 8 заданий
//   DEMO_BULK=1   — плюс ещё 15 заданий (чтобы увидеть вторую страницу списка)

import 'auth.dart';
import 'db.dart';

const demoEmail = 'demo@eduplan.md';
const demoPassword = 'demo1234';

// (название, преподаватель, аудитория, день недели, начало)
const _courses = <(String, String, String, int, String)>[
  ('PAM', 'asist. univ. Leah Arcadie', '215', 1, '09:45'),
  ('lab. IP', 'asist. univ. Seniușin Anton', '215', 1, '11:30'),
  ('ASR · нечётная неделя', 'conf. univ., dr. Moraru Victor', '312', 1, '13:30'),
  ('c. Administrarea si securitatea retelelor · чётная неделя', 'conf. univ., dr. Moraru Victor', '401', 1, '13:30'),
  ('CC', 'asist. univ. Kapusteanschi Maxim', '114', 1, '15:15'),
  ('c. PAM', 'asist. univ. Antohi Ionel', '604', 2, '13:30'),
  ('c. Cloud Computing', 'conf. univ., dr. hab. Șișianu Sergiu', '401', 2, '15:15'),
  ('TH', 'asist. univ. Seniușin Anton', '215', 2, '17:00'),
  ('TTGE', 'asist. univ. Spatari Andrei', '215', 3, '17:00'),
  ('c. Tehnici și tehnologii de guvernare electronică', 'lect. univ. Croitor Elena', '101', 3, '18:45'),
  ('c. Administrarea si securitatea retelelor', 'conf. univ., dr. Moraru Victor', '401', 4, '13:30'),
  ('c. Ingineria programării', 'conf. univ., dr. Cărbune Viorel', '401', 4, '15:15'),
  ('lab. ASR', 'asist. univ. Seniușin Anton', '114', 4, '17:00'),
  ('c. Testare Hardware', 'conf. univ., dr. Sudacevschi Viorica', '401', 5, '11:30'),
  ('c. Proiectarea sistemelor încorporate', 'conf. univ., dr. Calmîcov Igor', '310', 5, '13:30'),
  ('lab. PSÎ', 'conf. univ., dr. Calmîcov Igor', '215', 5, '15:15'),
];

// (номер курса в списке выше, название, дедлайн через N дней, статус, приоритет)
const _assignments = <(int, String, int, String, String)>[
  (1, 'Лабораторная №2: статический UI приложения', 3, 'in_progress', 'high'),
  (2, 'Отчёт по лабораторной: UML-диаграммы проекта', 1, 'todo', 'high'),
  (13, 'Отчёт: настройка OSPF и маршрутизации', 7, 'todo', 'medium'),
  (5, 'Лабораторная: контейнеризация приложения в Docker', 12, 'in_progress', 'high'),
  (8, 'Реферат: методы тестирования аппаратуры', -2, 'done', 'medium'),
  (9, 'Эссе: электронное управление в Молдове', 16, 'todo', 'medium'),
  (16, 'Лабораторная: работа с GPIO микроконтроллера', 2, 'todo', 'low'),
  (12, 'Эссе: сравнение моделей жизненного цикла ПО', 21, 'done', 'low'),
];

/// Создаёт демо-данные, только если в базе ещё нет ни одного пользователя.
void seedDemoData({bool bulk = false}) {
  final existing = db.select('SELECT COUNT(*) AS n FROM users');
  if ((existing.first['n'] as int) > 0) return;

  db.execute(
    'INSERT INTO users (email, password_hash, name, created_at) '
    'VALUES (?, ?, ?, ?)',
    [demoEmail, hashPassword(demoPassword), 'Demo Student', nowIso()],
  );
  final userId = db.lastInsertRowId;

  final courseIds = <int>[];
  for (final c in _courses) {
    db.execute(
      'INSERT INTO courses '
      '(user_id, name, teacher, room, weekday, start_time, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [userId, c.$1, c.$2, c.$3, c.$4, c.$5, nowIso()],
    );
    courseIds.add(db.lastInsertRowId);
  }

  final today = DateTime.now();
  String deadline(int days) =>
      DateTime(today.year, today.month, today.day + days).toIso8601String();

  void addAssignment(
    int courseNo,
    String title,
    int days,
    String status,
    String priority,
  ) {
    db.execute(
      'INSERT INTO assignments '
      '(user_id, course_id, title, deadline, status, priority, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        userId,
        courseIds[courseNo - 1],
        title,
        deadline(days),
        status,
        priority,
        nowIso(),
      ],
    );
  }

  for (final a in _assignments) {
    addAssignment(a.$1, a.$2, a.$3, a.$4, a.$5);
  }
  if (bulk) {
    for (var i = 1; i <= 15; i++) {
      addAssignment(1, 'Учебное задание №$i', 20 + i, 'todo', 'low');
    }
  }
  print('Demo data created: $demoEmail / $demoPassword');
}

# Образ для Render: Dart-сервер EduPlan (Shelf + SQLite).
FROM dart:stable

# package:sqlite3 подгружает системную libsqlite3 (ссылка libsqlite3.so — в -dev).
RUN apt-get update \
 && apt-get install -y --no-install-recommends libsqlite3-dev \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Сначала зависимости — слой кэшируется, пока pubspec не менялся.
COPY pubspec.* ./
RUN dart pub get

COPY . .
RUN dart pub get --offline \
 && dart compile exe bin/server.dart -o /app/server_bin

# Порт берётся из переменной PORT (Render задаёт её сам), сервер слушает 0.0.0.0.
CMD ["/app/server_bin"]

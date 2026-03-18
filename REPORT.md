# Отчет по практической работе №7

## Тема
Работа с сетью в Flutter с использованием `Dio`, `Interceptor`, `pretty_dio_logger` и `get_it`.

## Цель работы
Разработать Flutter-приложение, которое получает данные из внешнего REST API (`api-ninjas.com`) и отображает их в интерфейсе. 

Реализовать требования на оценку 5:
1. Сетевые запросы через пакет `Dio`.
2. Собственный `Interceptor`, автоматически добавляющий API-ключ в заголовок.
3. Подключение `pretty_dio_logger` для логирования запросов и ответов.
4. Использование `get_it` для внедрения зависимостей.

## Кратко о приложении
Приложение называется **Ninja Exercises**. Оно позволяет:
1. Искать упражнения по названию.
2. Фильтровать упражнения по группе мышц.
3. Фильтровать по сложности (`beginner/intermediate/expert`).
4. Получать и отображать список упражнений с инструкциями.

Источник данных: endpoint `GET /exercises` API Ninja.

## Использованные зависимости
📌 **Файл:** `pr7_ninja/pubspec.yaml`

Добавлены пакеты:
1. `dio` - HTTP-клиент для выполнения сетевых запросов.
2. `pretty_dio_logger` - логирование сетевых операций в консоли.
3. `get_it` - сервис-локатор для управления зависимостями.

## Архитектура и расположение файлов
Основная логика разделена на блоки, чтобы код было удобно сопровождать и показывать в отчете.

📌 **Сетевая часть:**
1. `pr7_ninja/lib/network/api_constants.dart` - базовый URL, имя заголовка и API-ключ.
2. `pr7_ninja/lib/network/api_key_interceptor.dart` - interceptor для автоматического добавления `X-Api-Key`.
3. `pr7_ninja/lib/network/dio_client.dart` - создание и настройка экземпляра `Dio`, добавление interceptor-ов.

📌 **DI (внедрение зависимостей):**
1. `pr7_ninja/lib/di/service_locator.dart` - регистрация `Dio` и `ExercisesApiService` в `get_it`.

📌 **Функциональный модуль упражнений:**
1. `pr7_ninja/lib/features/exercises/data/exercise_model.dart` - модель данных упражнения.
2. `pr7_ninja/lib/features/exercises/data/exercises_api_service.dart` - класс для запроса `GET /exercises`.
3. `pr7_ninja/lib/features/exercises/presentation/exercises_page.dart` - экран с фильтрами и результатами.

📌 **Точка входа:**
1. `pr7_ninja/lib/main.dart` - инициализация DI и запуск приложения.

## Последовательность разработки

### Шаг 1. Подключение зависимостей
В `pubspec.yaml` были добавлены `dio`, `pretty_dio_logger`, `get_it`, после чего выполнен `flutter pub get`.

### Шаг 2. Конфигурация API
В файле `api_constants.dart` вынесены:
1. `baseUrl = https://api.api-ninjas.com/v1`
2. `apiKeyHeader = X-Api-Key`
3. API-ключ

Это избавляет от дублирования строк по проекту.

### Шаг 3. Реализация собственного Interceptor
В `api_key_interceptor.dart` создан класс `ApiKeyInterceptor extends Interceptor`.

В методе `onRequest(...)` автоматически добавляется заголовок:
`options.headers[ApiConstants.apiKeyHeader] = ApiConstants.apiKey;`

Таким образом, каждый запрос к API отправляется уже с нужной авторизацией.

### Шаг 4. Настройка Dio + pretty_dio_logger
В `dio_client.dart` создана функция `createDioClient()`:
1. Инициализируется `Dio` с `BaseOptions` (`baseUrl`, таймауты).
2. В цепочку interceptor-ов добавляется `ApiKeyInterceptor`.
3. Добавляется `PrettyDioLogger` для наглядных логов запросов в консоли.

### Шаг 5. Настройка DI через get_it
В `service_locator.dart`:
1. Создан глобальный экземпляр `GetIt`.
2. Зарегистрирован `Dio` как `LazySingleton`.
3. Зарегистрирован `ExercisesApiService`, который получает `Dio` из контейнера.

В `main.dart` перед запуском приложения вызывается `await setupDependencies();`.

### Шаг 6. Реализация сервиса и модели
В `exercise_model.dart` создан класс `Exercise` с полями:
1. `name`
2. `type`
3. `muscle`
4. `difficulty`
5. `instructions`
6. `equipment` (nullable)

В `exercises_api_service.dart` реализован метод `fetchExercises(...)`:
1. Формирует `queryParameters` на основе введенных фильтров.
2. Выполняет `GET /exercises`.
3. Проверяет формат ответа.
4. Преобразует JSON-список в `List<Exercise>`.

### Шаг 7. Реализация пользовательского интерфейса
В `exercises_page.dart` реализованы:
1. Поле ввода названия упражнения.
2. Dropdown фильтр по мышцам.
3. Dropdown фильтр по сложности.
4. Кнопка запуска поиска.
5. Список карточек с упражнениями.
6. Обработка состояний: `loading`, `error`, `empty`.
7. `RefreshIndicator` для повторной загрузки свайпом вниз.

Экран при запуске автоматически делает первый запрос (`initState -> _searchExercises()`).

## Что важно для проверки требований
Требования на оценку 5 закрыты полностью:
1. `Dio` используется для всех сетевых вызовов.
2. Собственный interceptor добавляет API-ключ в заголовок.
3. `pretty_dio_logger` подключен и работает в цепочке interceptor-ов.
4. `get_it` используется для управления зависимостями (`Dio` и `ExercisesApiService`).

## Проверка корректности
После реализации выполнены команды:
1. `flutter test`
2. `flutter analyze`

Результат:
1. Тесты проходят.
2. Статический анализатор ошибок не обнаруживает.

## Какие скриншоты удобно сделать для отчета
1. `pr7_ninja/pubspec.yaml` - подключенные зависимости.
2. `pr7_ninja/lib/network/api_key_interceptor.dart` - добавление API-ключа в заголовок.
3. `pr7_ninja/lib/network/dio_client.dart` - подключение interceptor-ов и `PrettyDioLogger`.
4. `pr7_ninja/lib/di/service_locator.dart` - регистрация зависимостей через `get_it`.
5. `pr7_ninja/lib/features/exercises/data/exercises_api_service.dart` - сетевой запрос `GET /exercises`.
6. `pr7_ninja/lib/features/exercises/presentation/exercises_page.dart` - UI + фильтры + вывод результатов.
7. Окно работающего приложения со списком упражнений.

## Вывод
В ходе практической работы разработано Flutter-приложение для работы с внешним API. 
Были применены современные инструменты работы с сетью (`Dio`), перехватчики (`Interceptor`), логирование (`pretty_dio_logger`) и внедрение зависимостей (`get_it`). 
Приложение имеет не демонстрационную, а практическую функциональность: поиск и фильтрацию упражнений с получением данных из сети и выводом детальной информации пользователю.

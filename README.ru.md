# NAMI · Судоку для iOS

[English](README.md) · [Архитектура](docs/ENGINEERING_CASE_STUDY.md) · [Проверки проекта](https://github.com/artemoffM8/nami/actions/workflows/verify.yml)

NAMI учит решать судоку шаг за шагом. Подсказка объясняет, почему из клетки можно исключить цифру. Затем тот же приём можно отработать на позиции из настоящей партии. Если пропустить день, накопленный прогресс сохранится.

**iOS 18+** · SwiftUI · SwiftData · Русский и английский интерфейс

| Главная | Партия | Слои подсказки | Путь техник | Упражнение |
|---|---|---|---|---|
| <img src="docs/screenshots/01-home.png" width="150" alt="Главный экран"> | <img src="docs/screenshots/02-board.png" width="150" alt="Доска судоку"> | <img src="docs/screenshots/03-hint.png" width="150" alt="Слои подсказки"> | <img src="docs/screenshots/04-dojo.png" width="150" alt="Учебный план"> | <img src="docs/screenshots/05-drill.png" width="150" alt="Упражнение"> |

## Как из подсказки получается упражнение

[Решатель](Packages/NamiDomain/Sources/NamiDomain/HumanSolver.swift) применяет [21 технику](Packages/NamiDomain/Sources/NamiDomain/SudokuTechnique.swift) в порядке возрастания сложности. Самый трудный шаг определяет рейтинг задачи. Для тренировки решатель останавливается перед первым применением выбранной техники.

Даже если цифры на двух досках совпадают, пометки в клетках могут различаться. На предыдущем шаге игрок уже мог исключить один из вариантов. Если заново вычислить варианты только по цифрам, исключённый кандидат вернётся и может открыть более простой ход. Поэтому [модуль тренировок](Packages/NamiDomain/Sources/NamiDomain/Dojo.swift) переносит в упражнение и предыдущие исключения. Это проверяют [тесты](Packages/NamiDomain/Tests/NamiDomainTests/DojoTests.swift).

## Как сохранить доску и счёт вместе

Один ход может поставить цифру, убрать несколько пометок и принести очки. При раздельной записи сбой может оставить игроку новую доску со старым счётом. NAMI объединяет все события одного действия в команду и сохраняет её в [журнале партии](Packages/NamiDomain/Sources/NamiDomain/SessionJournal.swift).

- [Тест воспроизведения](Packages/NamiDomain/Tests/NamiDomainTests/SessionJournalTests.swift#L259) сверяет восстановленную доску и счёт с исходной партией.
- [Тест отмены хода](Packages/NamiDomain/Tests/NamiDomainTests/SessionJournalTests.swift#L359) проверяет, что автоматически удалённые пометки вернулись.
- [Модуль подсчёта очков](Packages/NamiDomain/Sources/NamiDomain/SessionScore.swift) использует целые числа. Остаток от деления распределяется по порядку начисления очков. Выгодную клетку нельзя заранее приберечь для большого множителя.

## Проверка

Команды запускаются из корня репозитория на macOS 15+ с Xcode 26 и Python 3.12.

```bash
swift test --package-path Packages/NamiDomain
swift test --package-path Packages/NamiData
python3 Tools/verify_project.py
```

| Набор | Что проверяет |
| --- | --- |
| [NamiDomain](Packages/NamiDomain) · 164 теста | Решение, счёт, журнал, рейтинг и тренировки. На [15 контрольных задачах](Packages/NamiDomain/Tests/NamiDomainTests/SolverRegressionTests.swift) результаты Swift сверяются с эталонными значениями из Python по трём параметрам. |
| [NamiData](Packages/NamiData) · 12 тестов | Целостность прогресса и рейтинга в хранилище SwiftData в памяти. |
| [Проверки на Python](Tools/verify_project.py) | Структура проекта, ресурсы, локализация и работа решателя на [345 задачах каталога](App/Resources/Puzzles/classic.json). |

[GitHub Actions](.github/workflows/verify.yml) запускает проверки на Python под Linux. Оба набора тестов Swift запускаются отдельно на Mac. Интерфейс приложения и поведение на устройстве требуют отдельной проверки.

## Сборка

Минимальная версия системы — iOS 18.0. Проект использует языковой режим Swift 5. После добавления или перемещения исходных файлов пересоздайте проект.

```bash
python3 Tools/generate_xcodeproj.py
open NamiApp.xcodeproj
```

Выберите схему NamiApp и симулятор iPhone. Для запуска на устройстве замените заглушку идентификатором своей команды разработчиков, выполните команды ниже и заново откройте проект.

```bash
export NAMI_DEVELOPMENT_TEAM=XXXXXXXXXX
python3 Tools/generate_xcodeproj.py
```

## Документация

[Архитектура](docs/ENGINEERING_CASE_STUDY.md) · [Правила подсчёта очков](docs/SCORE_SPEC.md) · [Известные проблемы](PROJECT_STATUS.md) · [План замеров](docs/PERFORMANCE_PLAN.md)

## Лицензия

© 2026 artemoffM8. Код опубликован для ознакомления. Условия в [LICENSE](LICENSE).

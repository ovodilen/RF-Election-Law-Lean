# Схема публикуемых результатов

Схема будет версионироваться отдельно от юридического корпуса. Ни одно поле ниже не должно заполняться догадкой: неизвестные значения остаются null или получают состояние unresolved.

## Общие поля finding

| Поле | Тип | Значение |
|---|---|---|
| schema_version | integer | Версия формата |
| finding_id | string | Стабильный уникальный идентификатор |
| act_id | string | Акт из data/inventory.json |
| provision_id | string | Минимальный структурный адрес положения |
| family | enum | reference, numbering, wording, logic, outdated |
| kind | string | Конкретный подтип кандидата |
| status | enum | candidate, confirmed, rejected, unresolved, corrected |
| evidence_basis | enum | lean_kernel_proof, mechanical_check, official_record, independent_second_reading, unreviewed_candidate |
| source_path | string | Путь к архивированным байтам источника |
| source_sha256 | string | SHA-256 точной редакции исходного документа |
| source_url | string | Официальный HTTPS URL |
| edition_as_of | date | Дата редакции, подтверждённая источником |
| quote | string | Точная цитата, на которой основан кандидат |
| explanation | string | Проверяемое описание наблюдаемого дефекта |
| introduced_by | object or null | Поправка, внёсшая дефект, если это установлено |
| review | object | Первый и независимый повторный разбор |
| proof | object or null | Lean-теорема/путь доказательства, если оно действительно существует |

## Поля review

review.first_read и review.second_read содержат идентификатор проверяющего, дату, решение (confirm, reject, uncertain) и краткое обоснование. Для кандидатов семантических ошибок статус confirmed недопустим без независимого второго чтения. Данные о проверяющих хранятся в соответствии с политикой приватности проекта; публичный экспорт может использовать псевдонимы.

## Требования к доказательствам

- lean_kernel_proof требует точного Lean-модуля, имени теоремы и успешного CI для SHA коммита.
- mechanical_check требует версии скрипта, входных SHA-256 и воспроизводимого вывода.
- official_record требует официальной ссылки и точного документа/пункта.
- independent_second_reading требует двух отдельных решений и сохранённых оснований.
- Само наличие цитаты, предупреждения парсера или Lean-определения не является доказательством юридического дефекта.

## Экспорты

JSONL — канонический построчный экспорт; CSV — удобный плоский срез; SQLite — воспроизводимая база для запросов. Все представления одного набора должны строиться одним экспортёром из одной версии данных. Поля JSON остаются полными; в CSV вложенные поля сериализуются как JSON-строки.


## Схема правила (rules.jsonl)

Запись правила — не finding и не кандидат дефекта. Она фиксирует формализуемое предписание и соответствующую цитату. Канонический набор — одна JSON-строка на правило.

| Поле | Тип | Значение |
|---|---|---|
| schema_version | integer | Версия формата rules |
| rule_id | string | Стабильный уникальный идентификатор |
| act_id | string | Акт из data/inventory.json |
| provision_id | string | Статья/пункт |
| rule_family | string | Тип нормативного правила, например time_computation |
| rule_kind | string | Узкий тип временного правила |
| status | string | provisional_formalization до проверки редакции и контекста |
| source | object | URL, provenance, SHA-256, дата редакции и путь к архиву или null |
| quote | string | Дословный текст пункта |
| formal_rule | object | Входы, машинно читаемая формула и краткое толкование модели |
| lean | object | Lean module и список относящихся объявлений/теорем |
| limitations | string[] | Невключённые входные данные и границы модели |

`source.source_path` остаётся `null`, пока исходные байты не находятся в Git. `source.sha256` идентифицирует пользовательский экспорт, но при `transport_security=unencrypted_http` поле `server_authenticated_by_tls` обязано быть `false`. Такое правило не может повысить стадию покрытия акта.

`rules.csv` и `summary.json` — производные представления. Они пересоздаются из `rules.jsonl` командой `python tools/export_rules.py`; CI повторяет экспорт и проверяет отсутствие diff. Количество rules не суммируется с количеством findings.

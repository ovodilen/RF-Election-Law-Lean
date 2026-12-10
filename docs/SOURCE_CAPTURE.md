# Получение и фиксация исходного текста

Используются только локаторы официальных порталов:
- https://pravo.gov.ru/
- https://publication.pravo.gov.ru/

## Пользовательские исходные файлы

Пользователь ранее предоставил два файла:

| Акт | Имя файла | Размер, байт | SHA-256 |
|---|---|---:|---|
| 67-ФЗ | ФЗ-67-ФЗ-12_06_2002.rtf | 1 147 641 | 47d5f7afba226e3b0436e496a5f99825f126a676e040a50af45a3b140a67d5ba |
| Избирательный кодекс Тверской области | З-20-ЗО-07_04_2003.rtf | 1 316 092 | 0cbeeeae572704f1bd363eb0e69d3d43a851b180f84e8fb8169c966239217747 |

Файлы фактически являются MIME multipart/related web-архивами с HTML в Windows-1251. Они были получены пользователем по HTTP с pravo.gov.ru. Исходные байты и хэши сохранены в data/source_intake.json. HTTP не аутентифицирует сервер по TLS. Хэш доказывает тождество байтов, но не происхождение от официального сервера.

Обе исходные копии собраны в отдельный ZIP для локального импорта. В репозитории в sources/user-provided/ они появятся после выполнения команды импорта и commit/push пользователем или доверенным runner.

## Воспроизводимый импорт

Из корня репозитория после извлечения ZIP:

    python tools/import_user_sources.py --fz67 ".\\source-inbox\\ФЗ-67-ФЗ-12_06_2002.rtf" --tver-code ".\\source-inbox\\З-20-ЗО-07_04_2003.rtf"

Скрипт сверяет исходный размер и SHA-256 с data/source_intake.json, формат MIME multipart/related, наличие одного HTML payload, кодировку, заголовок, реквизиты, последнее указанное изменение, размер и SHA-256 декодированного HTML. Затем он сохраняет исходные байты без преобразования, формирует манифесты с явным unencrypted_http, перестраивает preview из тех же байтов и генерирует results/initial-structure.json.

Это архивация точной пользовательской копии в Git, а не подтверждение аутентичности официального сервера. После успешной команды:

    git add sources data/source_intake.json data/structure-preview results
    git commit -m "Archive user-provided election-law source exports"
    git push

## Отдельная HTTPS-проверка

Попытка повторно получить оба документа через HTTPS из GitHub Actions 10 декабря 2026 года закончилась сетевым тайм-аутом (urlopen error timed out). Следовательно, в этом запуске TLS-захват не получен. Этот факт не заменяется HTTP-копией.

Для будущего TLS-захвата доступен tools/capture_official_text.py: он разрешает только точные официальные хосты, HTTPS по умолчанию, запрещает внешние редиректы и HTTPS downgrade, сохраняет необработанные байты и SHA-256-манифест. До успешного TLS-захвата, проверки редакции и поправок coverage остаётся locator_recorded.

## Стадии

- locator_pending — точная карточка документа не найдена;
- locator_recorded — URL зарегистрирован;
- text_archived — официальный HTTPS-ответ сохранён с манифестом и SHA-256;
- structure_parsed — структурный разбор построен именно из архивированного официального ответа и связан с тем же SHA-256;
- norms_formalized — конкретные положения представлены в Lean;
- proofs_checked — доказательства Lean проходят сборку.

Пользовательская HTTP-копия в Git не удовлетворяет требованиям двух официальных стадий text_archived и structure_parsed. Coverage не повышается от одного наличия файла в репозитории.

## Проверки

    python -m unittest discover -s tests -p "test_*.py" -v
    python tools/validate_inventory.py
    python tools/validate_coverage.py

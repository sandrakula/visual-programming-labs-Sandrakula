# Лабораторная работа №8. Xano

| | |
|---|---|
| Студент | Evgeniy Sandrakula |
| Группа | СДП-ИИ-241 (SDP-II-241) |
| Дисциплина | Технологии визуального программирования |
| Тема | IoT Laboratory Measurements API |

## Цель и предметная область

Цель работы — создать в Xano серверную часть для учёта IoT-устройств, лабораторных работ и результатов измерений. По измерению можно определить, к какой работе оно относится и какое оборудование использовалось.

[Рабочее пространство Xano](https://x8ki-letl-twmt.n7.xano.io/workspace/171815-0/dashboard) · [API-группа Sandrakula SDP-II-241 — IoT API](https://x8ki-letl-twmt.n7.xano.io/workspace/171815-0/api/442604/dashboard)

**Backend** — серверная часть приложения. Она хранит данные, проверяет входные значения и выполняет запросы клиента. **API** — набор правил, по которым клиент обращается к серверу. **Endpoint** — конкретная операция API, которую определяют HTTP-метод и путь. Например, `GET /measurements/4` запрашивает измерение с ID 4.

## Модель, предложенная ИИ

Начальный промпт для Xano Agent содержал такое задание.

> Build and deploy an educational IoT Laboratory Measurements API in this Xano workspace. Workspace display name lab8-sandrakula-sdp-ii-241-api; API group display name Sandrakula SDP-II-241 — IoT API. Use only free features and do not touch any unrelated projects. No real data.

В том же запросе были заданы типы полей, строки для импорта, пять операций API и требования к пагинации. Модель связывает отдельное значение с конкретной лабораторной работой, а работу — с устройством.

```mermaid
erDiagram
    DEVICES ||--o{ LABS : "device_id"
    LABS ||--o{ MEASUREMENTS : "lab_id"
```

При уточнении модели названия таблиц получили префикс `sandrakula_sdp_ii_241`. Для даты самого измерения используется отдельное поле `measured_at`. Сортировка по `id` даёт однозначный порядок и позволяет листать набор, в котором есть разные единицы измерения.

## Таблицы и связи

| Таблица | Поля |
|---|---|
| `sandrakula_sdp_ii_241_devices` | `id` Integer, `name` Text, `device_type` Enum, `is_active` Boolean, `created_at` Timestamp |
| `sandrakula_sdp_ii_241_labs` | `id` Integer, `name` Text, `device_id` Reference, `duration_minutes` Integer, `status` Enum, `created_at` Timestamp |
| `sandrakula_sdp_ii_241_measurements` | `id` Integer, `lab_id` Reference, `name` Text, `value` Decimal, `unit` Text, `is_valid` Boolean, `measured_at` Timestamp |

`device_type` допускает `Microcontroller`, `Sensor`, `SBC`, `Module` и `Display`. Варианты `status` — `Planned`, `In progress` и `Completed`.

**Reference** — поле, которое связывает запись с записью из указанной таблицы. `Labs.device_id` указывает на `Devices.id`, а `Measurements.lab_id` — на `Labs.id`. Например, измерение температуры относится к работе Temperature monitoring, которая ссылается на датчик DHT22 Sensor.

В каждой таблице по 10 учебных записей. Данные загрузила внутренняя функция `sandrakula_sdp_ii_241_seed_data`. Она создаёт записи последовательно в порядке Devices → Labs → Measurements, а Xano выдаёт системные идентификаторы. Исходные наборы сохранены в [devices.csv](../data/devices.csv), [labs.csv](../data/labs.csv) и [measurements.csv](../data/measurements.csv).

## REST API

**CRUD** расшифровывается как Create, Read, Update, Delete. Это создание, чтение, обновление и удаление записей.

| Метод и путь | Назначение |
|---|---|
| `GET /measurements` | Читает список. При наличии `lab_id` оставляет измерения выбранной работы. |
| `GET /measurements/{id}` | Читает одну запись по ID. |
| `POST /measurements` | Создаёт измерение из полей `lab_id`, `name`, `value`, `unit`, `is_valid` и `measured_at`. Перед записью проверяет название, единицу измерения и наличие связанной работы. |
| `PATCH /measurements/{id}` | Обновляет только переданные поля записи. Проверяет новую ссылку на работу, если она указана. |
| `DELETE /measurements/{id}` | Удаляет выбранную запись. |

**Path-параметр** входит в сам адрес. В `/measurements/4` число `4` обозначает запись. **Query-параметр** указывается после знака вопроса. В `/measurements?lab_id=4&page=1` параметры фильтруют список и выбирают страницу.

**JSON** — текстовый формат передачи данных с полями и значениями. Например, результат измерения может включать `{"value":23.5,"unit":"C","is_valid":true}`.

## Function Stack

**Function Stack** — последовательность шагов, которую Xano выполняет при получении запроса. Query All Records читает коллекцию, Get Record ищет одну запись, а Has Record проверяет наличие связанной работы. Add Record создаёт запись, Patch Record применяет изменения к указанным полям, Delete Record удаляет запись. Conditional выбирает направление сортировки. Precondition выдаёт ошибку до записи в базу, если входные данные или ссылки не проходят проверку. Response определяет данные, которые получает клиент.

При первой проверке PATCH подставлял нули и пустые строки за некоторые пропущенные поля. В исправленной версии необязательные поля допускают `null`, а `set_ifnotnull` добавляет в обновление только заданные значения. Повторный тест подтвердил, что `0` и `false` сохраняются, а `name`, `lab_id`, `unit` и `measured_at` сохраняют прежние значения.

## Результаты реального тестирования

8 декабря 2026 года опубликованный API проверен HTTP-клиентом и через Swagger. Исходные ответы находятся в [http-responses.json](../tests/http-responses.json) и [pagination-responses.json](../tests/pagination-responses.json).

| Запрос | Результат |
|---|---|
| `GET /measurements` | HTTP 200. Первая страница содержит ID 1–5. Всего 10 записей. |
| `GET /measurements/4` | HTTP 200. LED forward voltage, 1,94 V. |
| `GET /measurements/2147483647` | HTTP 404. Измерение отсутствует. |
| `GET /measurements?lab_id=4` | HTTP 200. Одно измерение с ID 4. |
| `POST /measurements` | HTTP 200. Создана временная запись с ID 12. |
| `PATCH /measurements/12` | HTTP 200. `value` изменилось на `0`, `is_valid` на `false`. Остальные поля сохранились. |
| `PATCH /measurements/12` с отсутствующим `lab_id` | HTTP 404. Ссылка отклонена. |
| `DELETE /measurements/12` | HTTP 200. Повторный GET той же записи вернул HTTP 404. |
| `GET /measurements?per_page=10` | HTTP 200. Все 10 исходных записей на месте, ID 1–10. |

[Сценарий проверки](../tests/verify-api.mjs) повторяет запросы и удаляет свою временную запись после проверки. Для запуска используется Node.js и публичный адрес группы.

```bash
node lab8/tests/verify-api.mjs https://x8ki-letl-twmt.n7.xano.io/api:sandrakula-sdp-ii-241-iot-api lab8/tests
```

## Ачивка 2: Пагинация и сортировка

`page` задаёт номер страницы, `per_page` — размер страницы, а `sort` принимает `asc` или `desc` и задаёт порядок по `id`. По умолчанию используются `page=1`, `per_page=5` и `sort=asc`. При фильтрации Xano сначала выбирает нужные измерения, затем сортирует их и возвращает одну страницу вместе с метаданными. Метаданные показывают номер страницы, число выданных записей и общий размер отфильтрованного набора.

| Проверка | Реальный результат |
|---|---|
| Первая страница, `asc` | ID 1, 2, 3, 4, 5 |
| Вторая страница, `asc` | ID 6, 7, 8, 9, 10 |
| Первая страница, `desc` | ID 10, 9, 8, 7, 6 |
| Вторая страница, `desc`, в Swagger | HTTP 200, `curPage: 2`, `itemsReceived: 5`, `itemsTotal: 10` |
| `sort=sideways` | HTTP 400. Допустимы `asc` и `desc`. |

## Swagger

**Swagger** показывает документацию OpenAPI в браузере. В интерактивном интерфейсе можно посмотреть параметры, отправить запрос и проверить HTTP-статус и тело ответа.

[Открыть Swagger](https://x8ki-letl-twmt.n7.xano.io/api:sandrakula-sdp-ii-241-iot-api) · [Экспорт OpenAPI JSON](../exports/openapi.json) · [Экспорт XanoScript MultiDoc со схемой и записями](../exports/workspace.multidoc.xs)

Swagger показывает пять операций. В OpenAPI подтверждено, что `id` имеет тип параметра `path` и обязателен, а `lab_id`, `page`, `per_page` и `sort` имеют тип `query` и необязательны. Через Try it out выполнены GET по ID и GET списка с параметрами ачивки. MultiDoc выгружен из Workspace Settings с учебными записями.

## Промпты, использованные в Xano Agent

Ниже приведены фрагменты трёх отправленных запросов. Полные версии включали данные и XanoScript.

1. **Модель, начальные данные и API.** «Build and deploy an educational IoT Laboratory Measurements API in this Xano workspace. Workspace display name lab8-sandrakula-sdp-ii-241-api; API group display name Sandrakula SDP-II-241 — IoT API.» Далее в запросе указаны поля, 30 строк, REST-операции и требования к пагинации.
2. **Системные ID.** «In the seed function only, omit id from each db.add data map so the fresh empty tables generate IDs 1–10 in this existing insertion order and Xano keeps the sequence in sync for later POST.»
3. **Применение проверенных файлов.** «Apply the following 10 ready XanoScript files verbatim in this new draft, using the paths given. The workspace name is already set in Settings. Do not write, rename or delete anything in /workspace.»

## Освоенные компоненты

Workspace и его настройки, Database Tables, Enum, Table Reference, функция загрузки данных, API Group, Inputs, Function Stack, XanoScript, Run & Debug, Draft и Publish, Swagger, экспорт OpenAPI и MultiDoc.

## Скриншоты

| Файл | Что показано |
|---|---|
| [01-dashboard.png](../screenshots/01-dashboard.png) | Рабочее пространство и группа Sandrakula |
| [02-entity-model.png](../screenshots/02-entity-model.png) | Карточки сущностей и две связи в Xano |
| [03-devices.png](../screenshots/03-devices.png) | Десять устройств |
| [04-labs.png](../screenshots/04-labs.png) | Десять лабораторных со ссылками на оборудование |
| [05-measurements.png](../screenshots/05-measurements.png) | Десять исходных измерений после тестирования |
| [06-relations.png](../screenshots/06-relations.png) | Тип поля `device_id` в настройках таблицы Labs |
| [07-endpoints.png](../screenshots/07-endpoints.png) | Пять опубликованных операций |
| [08-function-stack.png](../screenshots/08-function-stack.png) | Проверки и Add Record в POST |
| [09-swagger.png](../screenshots/09-swagger.png) | Публичная документация группы |
| [10-api-response.png](../screenshots/10-api-response.png) | Реальный JSON-ответ GET по ID в Swagger |
| [11-achievement-settings.png](../screenshots/11-achievement-settings.png) | Настройки пагинации и сортировки в XanoScript |
| [12-achievement-result.png](../screenshots/12-achievement-result.png) | Реальная вторая страница при сортировке `desc` |

## Ограничение бесплатного тарифа

Сервер Xano ограничивал частоту 10 запросами за 20 секунд. Во время первого прогона запрос получил HTTP 429. Сценарий повторяет отклонённый запрос после паузы и сохраняет итоговый ответ.

## Вывод

В Xano получился работающий backend для учебных IoT-измерений. Связи позволяют переходить от измерения к работе и устройству. CRUD проверен на временной записи, а параметры списка позволяют читать нужную страницу с устойчивым порядком и общим количеством записей. Swagger и сохранённые HTTP-ответы дают возможность повторить демонстрацию.

## Шпаргалка для защиты

1. **0:00–0:40.** Назвать цель проекта и показать таблицы. Объяснить путь от измерения до устройства через две связи Reference.
2. **0:40–1:25.** Открыть Swagger, показать CRUD и выполнить `GET /measurements/4`. Сравнить обязательный ID в пути с необязательным фильтром `lab_id` в запросе списка.
3. **1:25–2:10.** Показать Function Stack и объяснить, что сервер проверяет существование лабораторной работы перед созданием записи.
4. **2:10–3:00.** Открыть первую и вторую страницы списка. Переключить сортировку на `desc`, показать порядок ID и поля метаданных. Указать, как проверили удаление временной записи и сохранность исходных данных.

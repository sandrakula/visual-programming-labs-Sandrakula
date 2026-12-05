# Лабораторная работа № 7. Моделирование данных в Notion

## 1. Титульная информация

- **Студент** — Evgeniy Sandrakula
- **Группа** — СДП-ИИ-241
- **Тема проекта** — IoT Equipment and Laboratory Management

## 2. Цель работы

Освоить базы данных Notion на примере учёта оборудования для IoT, планирования лабораторных работ и ведения задач. Настроить связи между записями, формулу, несколько представлений и действие по кнопке.

## 3. Предметная область

В каталоге оборудования хранятся устройства, их типы, состояние и дата покупки. Для лабораторной работы важны дата, длительность и устройство, с которым она проводится. В задаче фиксируются срок, приоритет, состояние выполнения и лабораторная работа, к которой она относится.

## 4. Промпт для генерации модели через ИИ

Краткая формулировка рабочего запроса.

> Спроектируй в Notion модель для проекта IoT Equipment and Laboratory Management. Используй три базы Devices, Labs и Tasks. Для оборудования сохрани тип, состояние и дату покупки. Для лабораторных работ задай даты, статусы и длительность в минутах. Для задач задай приоритет, дедлайн и статус. Свяжи каждую работу с устройством, а каждую задачу с работой через Relation. Предложи формулу результата, табличное и канбан-представления и кнопку для завершения текущей задачи. Подготовь по десять записей для каждой базы.

## 5. Ответ ИИ и полученная модель

В Notion реализована предложенная ИИ модель со связями `Tasks → Labs → Devices`. В каждой базе одна запись описывает один объект. Два поля Relation позволяют перейти от задачи к лабораторной работе и от работы к оборудованию. Результат задачи вычисляется из её статуса. Таблица и канбан-доска показывают одни и те же задачи.

| База | Свойства и типы |
|---|---|
| Devices | Name (Title), Type (Select), Status (Select), Purchase date (Date) |
| Labs | Name (Title), Date (Date), Status (Select), Device (Relation), Duration (Number) |
| Tasks | Name (Title), Priority (Select), Deadline (Date), Status (Select), Lab (Relation), Result (Formula), Mark done (Button) |

## 6. Уточнения после проверки модели

- Продолжительность каждой работы задана целым числом в минутах.
- Состояние оборудования, этап лабораторной работы и статус задачи используют отдельные наборы значений.
- Для каждой пары записей определена цель связи. В разделе 10 перечислены страницы, выбранные в свойствах Relation. При сверке выгрузки подтвердились все 20 связей.
- Даты работ и задач выбраны для учебного примера в ноябре и декабре 2026 года. Для завершённых, текущих и запланированных работ предусмотрены подходящие статусы.

## 7. Devices — Sandrakula SDP-II-241

В базе Devices десять устройств из [исходного набора](../data/Devices.csv). `Type` содержит значения `Microcontroller`, `SBC`, `Sensor`, `Module` и `Display`. В `Status` используются `Available`, `In use` и `In repair`. `Purchase date` хранит календарную дату из задания. Фильтр `Purchase date: This week` снят. В табличном представлении видны все десять строк.

## 8. Labs — Sandrakula SDP-II-241

В базе Labs десять работ из [подготовленного набора](../data/Labs.csv). Поле `Date` задаёт дату проведения, `Duration` — число минут, `Status` — `Planned`, `In progress` или `Completed`. Поле `Device` связывает работу с оборудованием.

## 9. Tasks — Sandrakula SDP-II-241

В базе Tasks десять задач из [подготовленного набора](../data/Tasks.csv). `Priority` принимает `Low`, `Medium` или `High`, а `Status` — `To do`, `In progress` или `Done`. Поле `Deadline` хранит срок. Поле `Lab` связывает задачу с работой, `Result` показывает результат, а `Mark done` завершает задачу.

## 10. Связи Relation

| Tasks · Name | Tasks · Lab / Labs · Name | Labs · Device / Devices · Name |
|---|---|---|
| Prepare sensor wiring | Temperature monitoring | DHT22 Sensor |
| Calibrate distance sensor | Ultrasonic distance measurement | HC-SR04 |
| Test Wi-Fi connection | ESP32 Wi-Fi connection test | ESP32 DevKit |
| Configure Arduino pins | Arduino LED control | Arduino Uno |
| Set up Raspberry Pi gateway | Raspberry Pi sensor gateway | Raspberry Pi 4 |
| Register RFID cards | RFID access control | RFID RC522 |
| Design OLED output | OLED display output | OLED Display |
| Configure MQTT broker | ESP8266 MQTT communication | ESP8266 NodeMCU |
| Test relay switching | Relay automation | Relay Module |
| Record pressure readings | Atmospheric pressure measurement | BMP280 |

Свойство `Labs.Device` указывает на Devices, а `Tasks.Lab` — на Labs. Для учебного набора достаточно одной связанной страницы на запись. В интерфейсе проверен переход от `Prepare sensor wiring` к `Temperature monitoring`, затем к `DHT22 Sensor`. [Справка Notion о связях](https://www.notion.com/help/relations-and-rollups).

## 11. Формула Result

```notion
if(prop("Status") == "Done", "Completed", "Pending")
```

Для статуса `Done` формула возвращает `Completed`. Для `To do` и `In progress` она возвращает `Pending`. В таблице получено 4 значения `Completed` и 6 значений `Pending`. Проверены все три сценария на задачах `Prepare sensor wiring`, `Set up Raspberry Pi gateway` и `Configure MQTT broker`. [Синтаксис формул Notion](https://www.notion.com/help/formula-syntax).

## 12. Представления Table и Board

`Table` показывает названия, сроки, приоритеты, статусы, связанные работы и результаты. Для `Board` используется группировка по свойству `Status`. На доске проверены три задачи в `To do`, три в `In progress` и четыре в `Done`. [Справка Notion о Board](https://www.notion.com/help/boards).

## 13. Кнопка Mark done

Действие `Edit property` кнопки базы Tasks задаёт `Status = Done` для `This page`. В тесте на задаче `Design OLED output` статус стал `Done`, формула вернула `Completed`, а карточка перешла в колонку `Done`. После проверки восстановлен статус `In progress`. [Справка Notion о кнопках баз данных](https://www.notion.com/help/database-buttons).

## 14. Возможности Notion

В работе использованы свойства Title, Select, Date, Number, Relation, Formula и Button. Проверены связи между страницами, табличный и канбан-виды, фильтрация по дате, действие на текущей записи и экспорт с дочерними страницами.

**Реализованные дополнительные возможности**

- Ачивка №8 — сложная формула.

### Ачивка 8: Сложная формула

В базе Tasks реализовано вычисляемое свойство Result с использованием условной конструкции `if`.

Формула проверяет `Status`.

- Если `Status = Done`, возвращает `Completed`.
- Во всех остальных случаях возвращает `Pending`.

Результат автоматически обновляется при изменении статуса задачи. Работа подтверждена скриншотом [07-formula.png](../screenshots/07-formula.png).

## 15. Примеры AI-промптов

1. «Перенеси десять устройств со скриншота в набор для импорта в Notion. Сохрани названия, типы, статусы и календарные даты».
2. «Сопоставь каждой лабораторной работе подходящее устройство и придумай задачу, напрямую связанную с этой работой».
3. «Подбери даты, продолжительность, дедлайны и статусы так, чтобы получились завершённые, текущие и запланированные работы».
4. «Составь формулу Notion, которая возвращает Completed при Done и Pending во всех остальных случаях. Предложи способ проверить формулу и кнопку на тех же данных».

## 16. Ограничения тарифа

Ограничения тарифа при выполнении обязательных пунктов не встретились. Доступ к рабочей странице требует входа в аккаунт с правами на неё.

## 17. Главная страница и экспорт

[Sandrakula — SDP-II-241 — IoT Lab Workspace](https://app.notion.com/p/Sandrakula-SDP-II-241-IoT-Lab-Workspace-42d10fcb2bcb8027a4d5f0f90c40f3e5) доступна после авторизации. На главной проверены имя, группа, описание проекта и ссылки на Devices, Labs и Tasks. Там же размещена схема сущностей.

Из Notion выполнен экспорт `Markdown & CSV` с дочерними страницами. В [экспорте главной страницы](../exports/Sandrakula%20%E2%80%94%20SDP-II-241%20%E2%80%94%20IoT%20Lab%20Workspace%2042d10fcb2bcb8027a4d5f0f90c40f3e5.md) есть ссылки на три выгруженные базы. В исходной структуре экспорта сохранены 37 файлов. CSV из `lab7/data/` содержат исходный учебный набор. [Справка Notion об экспорте](https://www.notion.com/help/export-your-content).

## 18. Скриншоты

Девять снимков рабочего пространства сохранены в `lab7/screenshots/`.

| Имя файла | Что показывает |
|---|---|
| [01-main-page.png](../screenshots/01-main-page.png) | Главная страница с титульными данными и ссылками |
| [02-entity-model.png](../screenshots/02-entity-model.png) | Модель трёх сущностей на странице Notion |
| [03-devices.png](../screenshots/03-devices.png) | Таблица оборудования |
| [04-labs.png](../screenshots/04-labs.png) | Таблица лабораторных работ |
| [05-tasks.png](../screenshots/05-tasks.png) | Таблица задач |
| [06-relations.png](../screenshots/06-relations.png) | Заполненные связи с возможностью открыть связанные страницы |
| [07-formula.png](../screenshots/07-formula.png) | Формула Result и её результат |
| [08-views.png](../screenshots/08-views.png) | Представления Table и Board, группировка карточек по статусу |
| [09-button.png](../screenshots/09-button.png) | Настройка или видимый результат нажатия кнопки Mark done |

## 19. Выводы

В Notion я собрал три связанные базы и на тестовых записях проверил переход от задачи к оборудованию. Описание устройства хранится в одном месте, а его карточка доступна из любой связанной работы. Когда задача закрывается, формула сама обновляет результат, а доска переносит карточку в нужную колонку. Состояние проекта зафиксировано скриншотами и выгрузкой.

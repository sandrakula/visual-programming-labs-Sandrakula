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

> Спроектируй в Notion модель для проекта IoT Equipment and Laboratory Management. Используй три базы Devices, Labs и Tasks. Для оборудования сохрани тип, состояние и дату покупки. Для лабораторных работ задай даты, статусы и длительность в минутах. Для задач задай приоритет, дедлайн и статус. Свяжи каждую работу с устройством, а каждую задачу с работой через Relation. Предложи формулу результата, табличное и канбан-представления и кнопку для завершения текущей задачи. Подготовь по десять записей для каждой базы.

## 5. Ответ ИИ и полученная модель

ИИ предложил три базы со связями `Tasks → Labs → Devices`. В каждой базе одна запись описывает один объект. Два поля Relation позволяют перейти от задачи к лабораторной работе и от работы к оборудованию. Результат задачи вычисляется из её статуса. Таблица и канбан-доска показывают одни и те же задачи.

| База | Свойства и типы |
|---|---|
| Devices | Name (Title), Type (Select), Status (Select), Purchase date (Date) |
| Labs | Name (Title), Date (Date), Status (Select), Device (Relation), Duration (Number) |
| Tasks | Name (Title), Priority (Select), Deadline (Date), Status (Select), Lab (Relation), Result (Formula), Mark done (Button) |

## 6. Уточнения после проверки модели

- Продолжительность каждой работы задана целым числом в минутах.
- Состояние оборудования, этап лабораторной работы и статус задачи используют отдельные наборы значений.
- Для каждой пары записей определена цель связи. В таблицах ниже приведены имена страниц, которые нужно выбрать в свойствах Relation при настройке в Notion.
- Даты работ и задач выбраны для учебного примера в ноябре и декабре 2026 года. Для завершённых, текущих и запланированных работ предусмотрены подходящие статусы.

## 7. Devices — Sandrakula SDP-II-241

В [наборе Devices](../data/Devices.csv) десять устройств. `Type` содержит значения `Microcontroller`, `SBC`, `Sensor`, `Module` и `Display`. В `Status` используются `Available`, `In use` и `In repair`. `Purchase date` хранит календарную дату из задания. При проверке вида Devices должны быть видны все десять строк. Если установлен фильтр `Purchase date: This week`, его нужно снять.

## 8. Labs — Sandrakula SDP-II-241

В [наборе Labs](../data/Labs.csv) десять работ. Поле `Date` задаёт дату проведения, `Duration` — число минут, `Status` — `Planned`, `In progress` или `Completed`. Поле `Device` связывает работу с оборудованием.

## 9. Tasks — Sandrakula SDP-II-241

В [наборе Tasks](../data/Tasks.csv) десять задач. `Priority` принимает `Low`, `Medium` или `High`, а `Status` — `To do`, `In progress` или `Done`. Поле `Deadline` хранит срок. Поле `Lab` связывает задачу с работой, `Result` показывает результат, а `Mark done` завершает задачу.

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

Свойство `Labs.Device` указывает на Devices, а `Tasks.Lab` — на Labs. Для учебного набора достаточно одной связанной страницы на запись. Контрольный переход в Notion проходит от `Prepare sensor wiring` к `Temperature monitoring`, затем к `DHT22 Sensor`. [Справка Notion о связях](https://www.notion.com/help/relations-and-rollups).

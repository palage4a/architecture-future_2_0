# Роадмап изменений — «Будущее 2.0»

## Контекст

Роадмап описывает поэтапную трансформацию IT-ландшафта «Будущего 2.0» от текущего состояния (монолитный DWH на SQL Server 2008, PowerBuilder, ESB) к целевой облачной архитектуре на Yandex Cloud по паттерну Data Mesh. Горизонт планирования — **12 месяцев**.

Каждый этап привязан к бизнес-целям SPRINT.md:
- Портал самообслуживания
- Независимое развитие доменов
- Интеграция новых бизнесов
- Скорость принятия решений
- Качество медицинских и финансовых сервисов
- Снижение затрат

---

## Визуальная шкала роадмапа

```text
Месяц:  1   2   3   4   5   6   7   8   9   10  11  12
        |--- Q1 ---|--- Q2 ---|--- Q3 ---|--- Q4 ---|
Этап 0: [Foundation & Compliance              ]
Этап 1:            [Data Platform & Self-Service Portal      ]
Этап 2:                       [Domain Independence & Event-Driven Arch ]
Этап 3:                                   [Advanced Analytics & AI/ML Scale]
```

---

## Этап 0. Foundation & Compliance (Месяцы 1–3)

**Цель этапа:** создать безопасную и управляемую облачную основу для всех последующих изменений. Закрыть критичные compliance-риски и подготовить инженерные практики.

**Адресуемые проблемы (Task 1):** P1 (SQL Server 2008 EOL), P3 (разделение мед/фин данных), P10 (отсутствие эластичности).

### Работы

| ID | Работа | Результат | Ответственная команда | Необходимые ресурсы |
|----|--------|-----------|----------------------|---------------------|
| 0.1 | Развёртывание Landing Zone в Yandex Cloud | Изолированные сети (VPC), подсети, NAT, IAM-роли, аудит логов | Platform / Cloud Team | Yandex Cloud, Terraform, сетевые инженеры |
| 0.2 | Создание PCI-DSS периметра для Fintech Domain | Изолированное окружение для Payments Gateway, сегментация сети | Fintech Team + Security | Yandex Cloud, IAM, WAF, аудит PCI-DSS |
| 0.3 | Физическое разделение медицинских и финансовых данных | Medical Domain и Fintech Domain размещены в разных VPC/кластерах с отдельными политиками доступа | Platform Team + Security | Managed PostgreSQL, IAM, Keycloak |
| 0.4 | Внедрение Infrastructure as Code (Terraform) | Все облачные ресурсы описаны декларативно, воспроизводимость сред | Platform / DevOps Team | Terraform, GitLab CI, state backend |
| 0.5 | Пилот CI/CD и внедрение observability | Базовые пайплайны для 1–2 сервисов, мониторинг (Prometheus/Grafana/Yandex Monitoring) | Platform / DevOps Team | GitLab CI, Helm, monitoring stack |
| 0.6 | Пилот Debezium CDC из SQL Server 2008 | Проверена непрерывная репликация исторических данных в Object Storage | Data Platform Team | Debezium, Kafka Connect, Object Storage |

### Ожидаемые результаты этапа 0

- Развёрнута облачная инфраструктура с разделением доменов.
- Compliance-риски по 152-ФЗ и PCI-DSS снижены за счёт физической изоляции.
- Все изменения инфраструктуры версионируются в Terraform.
- Готов CI/CD для последующих сервисов.

### Бизнес-цели

| Бизнес-цель | Как достигается |
|-------------|-----------------|
| Качество медицинских и финансовых сервисов | Физическое разделение данных, PCI-DSS периметр |
| Снижение затрат | Отказ от ручного развёртывания, облачная эластичность |
| Интеграция новых бизнесов | Стандартизированная Landing Zone |

---

## Этап 1. Data Platform & Self-Service Portal (Месяцы 3–6)

**Цель этапа:** запустить аналитическую платформу и портал самообслуживания, чтобы бизнес-пользователи могли самостоятельно строить отчёты.

**Адресуемые проблемы (Task 1):** P2 (отчёты часами), P5 (нет self-service), P8 (нет каталога данных).

### Работы

| ID | Работа | Результат | Ответственная команда | Необходимые ресурсы |
|----|--------|-----------|----------------------|---------------------|
| 1.1 | Развёртывание Managed ClickHouse | Аналитические БД для Medical и Fintech доменов | Data Platform Team | Managed ClickHouse, Terraform |
| 1.2 | Развёртывание Managed PostgreSQL | Операционные БД для CIS и Core Banking | Medical Team / Fintech Team | Managed PostgreSQL, Terraform |
| 1.3 | Миграция исторических данных из SQL Server 2008 | Данные реплицируются через CDC в Object Storage и ClickHouse | Data Platform Team | Debezium, Data Proc, Object Storage |
| 1.4 | Запуск Self-Service Portal на Yandex DataLens | Портал с аутентификацией, Row-Level Security, каталогом данных | Platform / BI Team | DataLens, Data Catalog, IAM |
| 1.5 | Создание Data Catalog и data lineage | Бизнес-пользователи видят доступные датасеты, их качество и происхождение | Data Governance Team | Data Catalog, DQ checks |
| 1.6 | Миграция ключевых отчётов Power BI → DataLens | 20–30 критичных отчётов доступны в портале | BI Team | DataLens, ClickHouse |

### Ожидаемые результаты этапа 1

- Сложные отчёты строятся за секунды вместо часов.
- Бизнес-пользователи могут самостоятельно создавать отчёты через DataLens.
- Данные каталогизированы, доступны метаданные и lineage.
- Legacy DWH остаётся read-only, новая логика не добавляется.

### Бизнес-цели

| Бизнес-цель | Как достигается |
|-------------|-----------------|
| Портал самообслуживания | DataLens + Data Catalog + RLS |
| Скорость принятия решений | ClickHouse вместо SQL Server, self-service |
| Качество сервисов | Каталог данных, lineage, мониторинг качества |

---

## Этап 2. Domain Independence & Event-Driven Architecture (Месяцы 6–9)

**Цель этапа:** разделить систему на независимые домены, заменить ESB на event-driven интеграцию и обновить операционный UI клиник.

**Адресуемые проблемы (Task 1):** P4 (логика в DWH), P6 (PowerBuilder), P7 (ESB coupling).

### Работы

| ID | Работа | Результат | Ответственная команда | Необходимые ресурсы |
|----|--------|-----------|----------------------|---------------------|
| 2.1 | Развёртывание Managed Kafka + пилот Schema Registry | Event Bus готов к доменной интеграции, контракты проверены на ключевых топиках | Platform Team | Managed Kafka, Schema Registry |
| 2.2 | Пилот data product contracts | Medical и Fintech публикуют первые события по согласованным контрактам | Medical Team / Fintech Team | Kafka, Protobuf/Avro, Schema Registry |
| 2.3 | Миграция интеграций с ESB на распределённую event-driven архитектуру | Функции ESB распределены: асинхронная маршрутизация → Managed Kafka + Kafka Streams, синхронные вызовы → API Gateway, бизнес-логика → доменные сервисы. Устранение tight coupling, отказоустойчивость | Integration Team | Kafka Connect, сервисные адаптеры, API Gateway |
| 2.4 | Замена PowerBuilder на CIS Web App (Go + React) | Web-интерфейс для операторов клиник, публикация доменных событий в Kafka | Medical Team | Managed Kubernetes, PostgreSQL, Kafka |
| 2.5 | Пилот API Gateway | Проверена синхронная маршрутизация для ограниченного набора междоменных API | Platform Team | Yandex API Gateway |
| 2.6 | Декомпозиция бизнес-логики из DWH в доменные сервисы | Логика клиник, банка и ИИ вынесена из хранимых процедур | Medical Team / Fintech Team / AI Team | Kubernetes, PostgreSQL |

### Ожидаемые результаты этапа 2

- Домены развиваются независимо: изменение в одном не требует регрессии других.
- ESB выведен из эксплуатации или ограничен legacy-вызовами.
- Операторы клиник работают в современном web-интерфейсе.
- Первые data products опубликованы по контрактам; подход готов к масштабированию на остальные домены.

### Бизнес-цели

| Бизнес-цель | Как достигается |
|-------------|-----------------|
| Независимое развитие доменов | Data Mesh, Kafka, доменные data products |
| Интеграция новых бизнесов | Стандартные Kafka-контракты |
| Снижение затрат | Отказ от ESB-сопровождения, меньше регрессионного тестирования |

---

## Этап 3. Advanced Analytics & AI/ML Scale (Месяцы 9–12)

**Цель этапа:** добавить real-time сценарии (антифрод, риск-скоринг), масштабировать ML-конвейер и подготовить платформу к подключению партнёров.

**Адресуемые проблемы (Task 1):** P10 (масштабирование), quality of service.

### Работы

| ID | Работа | Результат | Ответственная команда | Необходимые ресурсы |
|----|--------|-----------|----------------------|---------------------|
| 3.1 | Выбор и пилот stream processing для Anti-Fraud | Проверен real-time сценарий выявления мошеннических транзакций | Fintech Team | Data Streams / Kafka Streams / Flink, Python, ClickHouse |
| 3.2 | Пилот Risk Engine | Проверен кредитный скоринг в реальном времени | Fintech Team | ClickHouse, выбранный stream processing |
| 3.3 | Выбор и пилот MLOps-инструмента | Проверен контур обучения и версионирования моделей | AI Team | Data Proc, GPU VMs, MLflow / managed ML |
| 3.4 | Интеграция ML Serving с Inference API Gateway | Единая точка вызова ИИ-сервисов из клиник | AI Team + Platform Team | Kubernetes, API Gateway |
| 3.5 | Подготовка partner integration kit | Документация Kafka-контрактов, шаблоны подключения новых доменов | Platform Team + Architects | Kafka, Schema Registry, docs |
| 3.6 | Автомасштабирование и cost optimization | Политики auto-scaling для Kubernetes и ClickHouse, FinOps-дашборды | Platform / DevOps Team | Yandex Monitoring, Terraform |

### Ожидаемые результаты этапа 3

- Проверены real-time антифрод и риск-скоринг; выбран целевой stream processing.
- Проверен MLOps-конвейер для обучения и версионирования моделей.
- Архитектура готова к подключению фармацевтических и электроника-доменов.
- Инфраструктура автоматически масштабируется под нагрузку.

### Бизнес-цели

| Бизнес-цель | Как достигается |
|-------------|-----------------|
| Качество финтех-сервисов | Anti-Fraud, Risk Engine, PCI-DSS |
| Качество ИИ-сервисов | MLOps-пилот, GPU, MLflow / managed ML |
| Интеграция новых бизнесов | Partner integration kit |
| Снижение затрат | Auto-scaling, FinOps |

---

## Сводная таблица этапов

| Этап | Срок | Главная цель | Ключевые результаты | Критичные для бизнеса |
|------|------|--------------|---------------------|----------------------|
| **0. Foundation & Compliance** | Месяцы 1–3 | Безопасная облачная основа | Landing Zone, PCI-DSS, IAM, Terraform, CI/CD | Compliance, безопасность |
| **1. Data Platform & Portal** | Месяцы 3–6 | Self-service аналитика | ClickHouse, PostgreSQL, DataLens, Data Catalog | Скорость отчётности, self-service |
| **2. Domain Independence** | Месяцы 6–9 | Независимость доменов | Kafka, пилоты Schema Registry/API Gateway, CIS Web App | Time-to-market, гибкость |
| **3. Advanced Analytics & AI/ML** | Месяцы 9–12 | Real-time и масштабирование | Пилоты Anti-Fraud, Risk Engine, MLOps, partner kit | Качество сервисов, масштабируемость |

---

## Зависимости между этапами

```text
Этап 0 (Foundation)
       │
       ▼
Этап 1 (Data Platform & Portal)
       │
       ├──> Нельзя запустить без Landing Zone и IAM
       └──> Зависит от CDC-пилота из Этапа 0
       │
       ▼
Этап 2 (Domain Independence)
       │
       ├──> Нужны ClickHouse/PostgreSQL из Этапа 1
       └──> Kafka и API Gateway нужны для real-time и AI/ML-сценариев Этапа 3
       │
       ▼
Этап 3 (Advanced Analytics)
       │
       └──> Нужны Kafka, API Gateway, доменные сервисы из Этапа 2
```

---

## Связь роадмапа с MoSCoW-приоритизацией (Task 1)

| MoSCoW | Этап роадмапа | Работы |
|--------|---------------|--------|
| **Must Have** | Этап 0 + Этап 1 | M1: миграция с SQL Server 2008, M2: разделение мед/фин данных, M3: портал самообслуживания |
| **Should Have** | Этап 2 | S1: Data Mesh, S2: Kafka вместо ESB, S3: Data Governance, S4: замена PowerBuilder |
| **Could Have** | Этап 3 | C1: real-time anti-fraud, C2: GPU ML pipeline, C3: CI/CD (завершение) |
| **Won't Have** | За горизонтом года | Полный вывод legacy DWH, подключение фарма/электроника |

---

## Команды и ресурсы

| Команда | Роль в роадмапе | Примерный состав |
|---------|-----------------|------------------|
| **Platform / Cloud Team** | Облачная инфраструктура, Landing Zone, Terraform, IAM | 3–4 инженера (DevOps, SRE, security) |
| **Data Platform Team** | ClickHouse, PostgreSQL, CDC, Data Proc, Kafka | 4–5 инженеров (Data Engineers) |
| **Data Governance Team** | Data Catalog, lineage, качество данных | 2–3 специалиста |
| **BI Team** | DataLens, миграция отчётов Power BI | 2–3 аналитика/разработчика |
| **Medical Team** | CIS Web App, Medical Data Lake, доменные события | 4–6 разработчиков (Go, React, SQL) |
| **Fintech Team** | Core Banking, Payments Gateway, Anti-Fraud, Risk Engine | 4–6 разработчиков (Go, Java, Python) |
| **AI Team** | ML Serving, ML Training Pipeline, MLOps-пилот | 3–4 ML-инженера |
| **Integration Team** | Миграция с ESB, Kafka-контракты, пилот API Gateway | 2–3 инженера |
| **Security / Compliance** | 152-ФЗ, PCI-DSS, аудит | 2 специалиста |

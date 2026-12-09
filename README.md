<div align="center">

# 🏦 Banking Management System

**Case 06 · PostgreSQL деректер қоры · Банктік аналитика**

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![pgAdmin](https://img.shields.io/badge/pgAdmin-4-336791?style=for-the-badge)
![Tables](https://img.shields.io/badge/Кестелер-15-0D9488?style=for-the-badge)
![SQL Tasks](https://img.shields.io/badge/SQL_тапсырмалар-20-7C3AED?style=for-the-badge)

[Жоба туралы](#жоба-туралы) · [Архитектура](#архитектура) · [Іске-қосу](#іске-қосу) · [SQL тапсырмалар](#sql-тапсырмалар)

</div>

---

## Жоба туралы

Коммерциялық банктің клиенттерін, шоттарын, карталарын, транзакцияларын, аударымдарын, несиелерін және депозиттерін басқаруға арналған реляциялық деректер қоры. Жоба SQL арқылы банктік көрсеткіштерді талдауға және PostgreSQL-де практикалық дағдыларды дамытуға бағытталған. Бұл оқу жобасы, толық веб-қосымша емес.

| Көрсеткіш | Мәні |
| :--- | ---: |
| Байланысқан кестелер | 15 |
| Демонстрациялық клиенттер | 5 |
| Банк филиалдары | 3 |
| Валюталар | 3 |
| Жаңа практикалық тапсырмалар | 20 |
| Бизнес-аналитика сұраныстары | 4 |

## Архитектура

```mermaid
flowchart LR
    C[Клиенттер] --> A[Банк шоттары]
    B[Филиалдар] --> A
    A --> K[Карталар]
    A --> T[Транзакциялар]
    A --> P[Төлемдер]
    A --> R[Аударымдар]
    A --> F[Комиссиялар]
    C --> L[Несиелер]
    L --> LP[Несие төлемдері]
    C --> D[Депозиттер]
    V[Валюталар мен анықтамалықтар] -.-> A
    V -.-> T
    V -.-> D
```

Толық 15 кестенің байланысы: [ER-диаграмма](docs/database_overview.md).

| Модуль | Кестелер | Қызметі |
| --- | --- | --- |
| Клиенттер мен филиалдар | `clients`, `branches` | Клиенттер мен банк бөлімшелері |
| Шоттар мен карталар | `accounts`, `account_types`, `cards`, `currencies` | Баланс, шот түрі, карта, валюта |
| Операциялар | `transactions`, `transaction_types`, `transfers`, `payments`, `fees` | Төлемдер, аударымдар, комиссиялар |
| Несие | `loans`, `loan_payments` | Несиелер, негізгі борыш және пайыздар |
| Депозит | `deposits`, `deposit_types` | Салымдар және жинақталған пайыз |

## Жоба құрылымы

```text
banking-management-system/
├── database/
│   ├── 01_create_tables.sql          # 15 кесте, PK/FK, CHECK
│   └── 02_insert_data.sql             # Демонстрациялық деректер
├── queries/
│   ├── 06_business_analysis.sql       # 4 бизнес-сұраныс
│   ├── 07_practice_tasks.md           # 20 тапсырма шарты
│   └── 08_practice_solutions.sql      # 20 SQL шешімі
├── docs/
│   └── database_overview.md          # ER-диаграмма, байланыстар
├── results/
│   └── analysis_summary.md            # Күтілетін нәтижелер
├── presentation/
│   └── Banking_Management_System_Presentation.pptx
└── README.md
```

## Іске-қосу

Талаптар: PostgreSQL 18 (немесе үйлесімді PostgreSQL нұсқасы), pgAdmin 4 немесе `psql`.

1. Репозиторийді жүктеңіз:

```bash
git clone https://github.com/idamethan-boop/banking-management-system.git
cd banking-management-system
```

2. pgAdmin арқылы `banking_db` атты жаңа бос база жасаңыз.
3. `banking_db` базасының Query Tool терезесінде `database/01_create_tables.sql`, кейін `database/02_insert_data.sql` файлдарын ретімен орындаңыз. Бастапқы скрипттер бос базаға арналған; қайта орындау қайталанатын жазбалар мен қателер тудыруы мүмкін.
4. `queries/06_business_analysis.sql` немесе `queries/08_practice_solutions.sql` файлындағы қажетті SELECT сұранысын орындаңыз.

Терминал нұсқасы (PostgreSQL құралдары PATH ішінде болса):

```bash
createdb -U postgres banking_db
psql -U postgres -d banking_db -v ON_ERROR_STOP=1 -f database/01_create_tables.sql
psql -U postgres -d banking_db -v ON_ERROR_STOP=1 -f database/02_insert_data.sql
psql -U postgres -d banking_db -v ON_ERROR_STOP=1 -f queries/08_practice_solutions.sql
```

## SQL тапсырмалар

| Деңгей | Саны | SQL тақырыптары |
| --- | ---: | --- |
| 🟢 Бастапқы | 7 | SELECT, WHERE, ORDER BY, JOIN, CASE |
| 🟡 Орташа | 7 | GROUP BY, HAVING, SUM, AVG, LEFT JOIN, EXISTS |
| 🔵 Күрделі | 6 | CTE, DENSE_RANK, терезелік функция, көп кестелік аналитика |

- [Тапсырмалардың шарттары](queries/07_practice_tasks.md)
- [Толық SQL шешімдері](queries/08_practice_solutions.sql)
- [Бизнес-аналитика](queries/06_business_analysis.sql)
- [Күтілетін нәтижелер](results/analysis_summary.md)

> Барлық жаңа сұраныстар деректерді тек оқиды. Әртүрлі валюталар айырбастау бағамынсыз бір сомаға қосылмайды. Деректер оқу мақсатында берілген.

---

<div align="center">

**Banking Management System · SQL Database Project · Case 06**

</div>

# Деректер қорының архитектурасы

15 кесте бір-бірімен бастапқы (`PRIMARY KEY`) және сыртқы (`FOREIGN KEY`) кілттер арқылы байланысады. Төмендегі диаграмма бастапқы SQL схемасының барлық сыртқы кілттерін көрсетеді. Үзік сызықтар идентификацияланбайтын байланыстарды білдіреді; міндетті емес сыртқы кілттер бөлек белгіленген.

```mermaid
erDiagram
    branches o|..o{ clients : branch
    clients ||..o{ accounts : owns
    branches ||..o{ accounts : manages
    account_types ||..o{ accounts : classifies
    currencies ||..o{ accounts : denominates
    accounts ||..o{ cards : has
    accounts ||..o{ transactions : records
    cards o|..o{ transactions : optional_card
    transaction_types ||..o{ transactions : classifies
    currencies ||..o{ transactions : denominates
    accounts ||..o{ transfers : sender
    accounts ||..o{ transfers : receiver
    currencies ||..o{ transfers : denominates
    transactions o|..o{ transfers : optional_transaction
    clients ||..o{ loans : borrows
    accounts ||..o{ loans : linked_account
    branches ||..o{ loans : issues
    currencies ||..o{ loans : denominates
    loans ||..o{ loan_payments : receives
    transactions o|..o{ loan_payments : optional_transaction
    clients ||..o{ deposits : owns
    accounts ||..o{ deposits : linked_account
    deposit_types ||..o{ deposits : classifies
    branches ||..o{ deposits : manages
    currencies ||..o{ deposits : denominates
    accounts ||..o{ fees : charges
    transactions o|..o{ fees : optional_transaction
    accounts ||..o{ payments : pays
    cards o|..o{ payments : optional_card
    currencies ||..o{ payments : denominates
```

| Кесте | PK | Негізгі қызметі |
| --- | --- | --- |
| `currencies` | currency_id | Валюталар |
| `branches` | branch_id | Филиалдар |
| `account_types` | account_type_id | Шот түрлері |
| `clients` | client_id | Клиенттер |
| `accounts` | account_id | Шоттар мен баланс |
| `cards` | card_id | Банктік карталар |
| `transaction_types` | transaction_type_id | Операция түрлері |
| `transactions` | transaction_id | Транзакциялар |
| `transfers` | transfer_id | Шоттар арасындағы аударымдар |
| `loans` | loan_id | Несиелер |
| `loan_payments` | payment_id | Несие төлемдері |
| `deposit_types` | deposit_type_id | Депозит түрлері |
| `deposits` | deposit_id | Депозиттер |
| `fees` | fee_id | Комиссиялар |
| `payments` | payment_id | Қызмет төлемдері |

## Тұтастық

- `PRIMARY KEY` — әр жазбаның бірегей идентификаторы.
- `FOREIGN KEY` — кестелер арасындағы байланыс.
- `UNIQUE` — қайталанбайтын IBAN, карта нөмірі және басқа бірегей өрістер.
- `CHECK` — баланс, пайыз, сома және аударым шарттарын тексеру.
- `NOT NULL` — міндетті деректер.

Бастапқы схема кейбір бизнес-ережелерді (мысалы, операция валютасының шот валютасына сәйкестігін) толық мәжбүрлемейді. Оқу аналитикасында валюталар бөлек есептеледі.

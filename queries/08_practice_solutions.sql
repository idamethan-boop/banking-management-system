-- ============================================================
-- BANKING MANAGEMENT SYSTEM | 20 SQL ПРАКТИКАЛЫҚ ТАПСЫРМА
-- PostgreSQL | SELECT only | 3 levels
-- ============================================================

-- Бастапқы деңгей (01–07)

-- 01. Белсенді клиенттерді алфавит бойынша шығару.
SELECT client_id, full_name, status
FROM clients
WHERE status = 'ACTIVE'
ORDER BY full_name;

-- 02. Балансы 300 000 теңгеден жоғары шоттарды табу.
SELECT a.account_id, c.full_name, a.balance, cu.code AS currency
FROM accounts a
JOIN clients c ON c.client_id = a.client_id
JOIN currencies cu ON cu.currency_id = a.currency_id
WHERE cu.code = 'KZT' AND a.balance > 300000
ORDER BY a.balance DESC;

-- 03. Клиенттердің филиалы мен қаласын көрсету.
SELECT c.full_name, b.name AS branch_name, b.city
FROM clients c
LEFT JOIN branches b ON b.branch_id = c.branch_id
ORDER BY c.client_id;

-- 04. Шоттардың түрлері мен валюталарын шығару.
SELECT a.account_id, c.full_name, at.name AS account_type,
       cu.code AS currency, a.balance
FROM accounts a
JOIN clients c ON c.client_id = a.client_id
JOIN account_types at ON at.account_type_id = a.account_type_id
JOIN currencies cu ON cu.currency_id = a.currency_id
ORDER BY a.account_id;

-- 05. Белсенді карталар және олардың иелері (нөмірдің соңғы 4 цифры).
SELECT c.full_name, RIGHT(k.card_number, 4) AS last_four,
       k.card_type, k.daily_limit, cu.code AS currency
FROM cards k
JOIN accounts a ON a.account_id = k.account_id
JOIN clients c ON c.client_id = a.client_id
JOIN currencies cu ON cu.currency_id = a.currency_id
WHERE k.status = 'ACTIVE'
ORDER BY k.card_id;

-- 06. Теңгедегі шоттарды баланс санаттарына бөлу.
SELECT a.account_id, c.full_name, a.balance,
       CASE WHEN a.balance >= 500000 THEN 'Жоғары'
            WHEN a.balance >= 200000 THEN 'Орташа'
            ELSE 'Төмен' END AS balance_category
FROM accounts a
JOIN currencies cu ON cu.currency_id = a.currency_id
JOIN clients c ON c.client_id = a.client_id
WHERE cu.code = 'KZT'
ORDER BY a.balance DESC;

-- 07. 100 000 теңге және одан жоғары транзакцияларды көрсету.
SELECT t.transaction_id, tt.name AS transaction_type,
       t.amount, t.created_at
FROM transactions t
JOIN transaction_types tt ON tt.transaction_type_id = t.transaction_type_id
JOIN currencies cu ON cu.currency_id = t.currency_id
WHERE cu.code = 'KZT' AND t.amount >= 100000
ORDER BY t.amount DESC, t.transaction_id;

-- Орташа деңгей (08–14)

-- 08. Әр валюта бойынша шот саны, жалпы және орташа баланс.
SELECT cu.code AS currency, COUNT(a.account_id) AS account_count,
       COALESCE(SUM(a.balance), 0) AS total_balance,
       ROUND(AVG(a.balance), 2) AS avg_balance
FROM currencies cu
LEFT JOIN accounts a ON a.currency_id = cu.currency_id
GROUP BY cu.code
ORDER BY cu.code;

-- 09. Әр филиалдағы клиенттер саны (клиенті жоқ филиал да шығады).
SELECT b.name, b.city, COUNT(c.client_id) AS client_count
FROM branches b
LEFT JOIN clients c ON c.branch_id = b.branch_id
GROUP BY b.branch_id, b.name, b.city
ORDER BY client_count DESC, b.name;

-- 10. Екі немесе одан көп транзакциясы бар шоттар.
SELECT a.account_id, c.full_name, COUNT(t.transaction_id) AS tx_count
FROM accounts a
JOIN clients c ON c.client_id = a.client_id
JOIN transactions t ON t.account_id = a.account_id
GROUP BY a.account_id, c.full_name
HAVING COUNT(t.transaction_id) >= 2
ORDER BY tx_count DESC, a.account_id;

-- 11. Картасы жоқ шоттарды анықтау.
SELECT a.account_id, c.full_name, a.status
FROM accounts a
JOIN clients c ON c.client_id = a.client_id
WHERE NOT EXISTS (SELECT 1 FROM cards k WHERE k.account_id = a.account_id)
ORDER BY a.account_id;

-- 12. Аяқталған аударымдар: жіберуші, алушы, сома және комиссия.
SELECT tr.transfer_id, sender.full_name AS sender,
       receiver.full_name AS receiver, cu.code AS currency,
       tr.amount, tr.commission
FROM transfers tr
JOIN accounts fa ON fa.account_id = tr.from_account_id
JOIN accounts ta ON ta.account_id = tr.to_account_id
JOIN clients sender ON sender.client_id = fa.client_id
JOIN clients receiver ON receiver.client_id = ta.client_id
JOIN currencies cu ON cu.currency_id = tr.currency_id
WHERE tr.status = 'COMPLETED'
ORDER BY tr.transfer_id;

-- 13. Белсенді депозиттердің әр валюта бойынша жалпы сомасы мен пайызы.
SELECT cu.code AS currency, COUNT(*) AS deposit_count,
       SUM(d.amount) AS principal_total,
       SUM(d.accrued_interest) AS interest_total,
       SUM(d.amount + d.accrued_interest) AS total_with_interest
FROM deposits d
JOIN currencies cu ON cu.currency_id = d.currency_id
WHERE d.status = 'ACTIVE'
GROUP BY cu.code
ORDER BY cu.code;

-- 14. Провайдер мен валюта бойынша төленген қызметтердің сомасы.
SELECT p.provider_name, cu.code AS currency,
       COUNT(*) AS payment_count, SUM(p.amount) AS total_paid
FROM payments p
JOIN currencies cu ON cu.currency_id = p.currency_id
WHERE p.status = 'PAID'
GROUP BY p.provider_name, cu.code
ORDER BY cu.code, total_paid DESC;

-- Күрделі деңгей (15–20)

-- 15. Несие бойынша төленген негізгі борыш және қалған негізгі борыш.
-- Бұл пайыздар мен айыппұлдарды қоспайтын есептік қалдық.
WITH paid AS (
    SELECT loan_id, SUM(principal_part) AS principal_paid,
           SUM(interest_part) AS interest_paid
    FROM loan_payments
    GROUP BY loan_id
)
SELECT l.loan_id, c.full_name, cu.code AS currency,
       l.principal_amount, COALESCE(p.principal_paid, 0) AS principal_paid,
       COALESCE(p.interest_paid, 0) AS interest_paid,
       l.principal_amount - COALESCE(p.principal_paid, 0) AS principal_remaining
FROM loans l
JOIN clients c ON c.client_id = l.client_id
JOIN currencies cu ON cu.currency_id = l.currency_id
LEFT JOIN paid p ON p.loan_id = l.loan_id
ORDER BY l.loan_id;

-- 16. Мерзімі өткен несиелер және кешіктірілген төлемдер саны.
WITH late AS (
    SELECT loan_id, COUNT(*) FILTER (WHERE is_overdue) AS late_count
    FROM loan_payments
    GROUP BY loan_id
)
SELECT l.loan_id, c.full_name, l.status, l.due_date,
       COALESCE(lp.late_count, 0) AS late_count
FROM loans l
JOIN clients c ON c.client_id = l.client_id
LEFT JOIN late lp ON lp.loan_id = l.loan_id
WHERE l.status = 'OVERDUE' OR COALESCE(lp.late_count, 0) > 0
ORDER BY late_count DESC, l.loan_id;

-- 17. Әр валютадағы ең жоғары балансқа ие 3 орын (тең баланс — тең орын).
WITH ranked AS (
    SELECT a.account_id, c.full_name, cu.code AS currency, a.balance,
           DENSE_RANK() OVER (PARTITION BY cu.code ORDER BY a.balance DESC) AS place
    FROM accounts a
    JOIN clients c ON c.client_id = a.client_id
    JOIN currencies cu ON cu.currency_id = a.currency_id
)
SELECT account_id, full_name, currency, balance, place
FROM ranked
WHERE place <= 3
ORDER BY currency, place, account_id;

-- 18. Айлық транзакция көлемі және валюта бойынша жинақталған көлем.
WITH monthly AS (
    SELECT DATE_TRUNC('month', t.created_at)::date AS month,
           cu.code AS currency, COUNT(*) AS tx_count, SUM(t.amount) AS volume
    FROM transactions t
    JOIN currencies cu ON cu.currency_id = t.currency_id
    GROUP BY DATE_TRUNC('month', t.created_at)::date, cu.code
)
SELECT month, currency, tx_count, volume,
       SUM(volume) OVER (PARTITION BY currency ORDER BY month
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_volume
FROM monthly
ORDER BY currency, month;

-- 19. Клиенттің әр валютадағы шот балансы және белсенді депозиті.
-- Бөлек агрегаттау JOIN кезінде сомалардың көбеюін болдырмайды.
WITH account_totals AS (
    SELECT client_id, currency_id, SUM(balance) AS balance_total
    FROM accounts GROUP BY client_id, currency_id
), deposit_totals AS (
    SELECT client_id, currency_id, SUM(amount) AS deposit_total
    FROM deposits WHERE status = 'ACTIVE'
    GROUP BY client_id, currency_id
), client_currencies AS (
    SELECT client_id, currency_id FROM account_totals
    UNION
    SELECT client_id, currency_id FROM deposit_totals
)
SELECT c.full_name, cu.code AS currency,
       COALESCE(a.balance_total, 0) AS account_balance,
       COALESCE(d.deposit_total, 0) AS active_deposits
FROM client_currencies cc
JOIN clients c ON c.client_id = cc.client_id
JOIN currencies cu ON cu.currency_id = cc.currency_id
LEFT JOIN account_totals a ON a.client_id = cc.client_id AND a.currency_id = cc.currency_id
LEFT JOIN deposit_totals d ON d.client_id = cc.client_id AND d.currency_id = cc.currency_id
ORDER BY c.client_id, cu.code;

-- 20. Филиалдар бойынша әр валютадағы транзакция көлемінің үлесі (%).
WITH branch_volume AS (
    SELECT b.branch_id, b.name, cu.code AS currency,
           COUNT(*) AS tx_count, SUM(t.amount) AS total_volume
    FROM branches b
    JOIN accounts a ON a.branch_id = b.branch_id
    JOIN transactions t ON t.account_id = a.account_id
    JOIN currencies cu ON cu.currency_id = t.currency_id
    GROUP BY b.branch_id, b.name, cu.code
)
SELECT name AS branch_name, currency, tx_count, total_volume,
       ROUND(100.0 * total_volume /
             NULLIF(SUM(total_volume) OVER (PARTITION BY currency), 0), 2) AS volume_share_pct
FROM branch_volume
ORDER BY currency, volume_share_pct DESC, branch_id;

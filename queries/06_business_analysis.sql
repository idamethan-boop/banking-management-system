-- Case 06 | Бизнес-аналитика
-- 1. Шоттар бойынша орташа және жалпы баланс
SELECT at.name AS account_type,
       cu.code AS currency,
       COUNT(a.account_id) AS total_accounts,
       ROUND(AVG(a.balance), 2) AS avg_balance,
       SUM(a.balance) AS total_balance
FROM accounts a
JOIN account_types at ON a.account_type_id = at.account_type_id
JOIN currencies cu ON a.currency_id = cu.currency_id
GROUP BY at.name, cu.code
ORDER BY cu.code, at.name;

-- 2. Мерзімі өткен несиелер (әр несие бір рет көрсетіледі)
SELECT c.full_name, l.loan_id, l.principal_amount,
       cu.code AS currency, l.due_date, l.status
FROM loans l
JOIN clients c ON l.client_id = c.client_id
JOIN currencies cu ON l.currency_id = cu.currency_id
WHERE l.status = 'OVERDUE'
   OR EXISTS (SELECT 1 FROM loan_payments lp
              WHERE lp.loan_id = l.loan_id AND lp.is_overdue = TRUE)
ORDER BY l.loan_id;

-- 3. Транзакциялар көлемі (валюталар бөлек)
SELECT tt.name AS transaction_type, cu.code AS currency,
       COUNT(*) AS tx_count, SUM(t.amount) AS total_volume
FROM transactions t
JOIN transaction_types tt ON t.transaction_type_id = tt.transaction_type_id
JOIN currencies cu ON t.currency_id = cu.currency_id
GROUP BY tt.name, cu.code
ORDER BY cu.code, total_volume DESC;

-- 4. Филиалдық белсенділік: алдын ала агрегаттау қайталануды болдырмайды.
WITH client_stats AS (
    SELECT branch_id, COUNT(*) AS clients_count
    FROM clients GROUP BY branch_id
), account_stats AS (
    SELECT branch_id, COUNT(*) AS accounts_count
    FROM accounts GROUP BY branch_id
), transaction_stats AS (
    SELECT a.branch_id, t.currency_id,
           COUNT(*) AS transactions_count, SUM(t.amount) AS total_tx_amount
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    GROUP BY a.branch_id, t.currency_id
)
SELECT b.name AS branch_name, b.city,
       COALESCE(cs.clients_count, 0) AS clients_count,
       COALESCE(ac.accounts_count, 0) AS accounts_count,
       cu.code AS currency,
       COALESCE(ts.transactions_count, 0) AS transactions_count,
       COALESCE(ts.total_tx_amount, 0) AS total_tx_amount
FROM branches b
LEFT JOIN client_stats cs ON cs.branch_id = b.branch_id
LEFT JOIN account_stats ac ON ac.branch_id = b.branch_id
LEFT JOIN transaction_stats ts ON ts.branch_id = b.branch_id
LEFT JOIN currencies cu ON cu.currency_id = ts.currency_id
ORDER BY b.branch_id, cu.code;

-- 1. Шоттар бойынша орташа баланс
SELECT 
    at.name AS account_type,
    cu.code AS currency,
    COUNT(a.account_id) AS total_accounts,
    ROUND(AVG(a.balance), 2) AS avg_balance
FROM accounts a
JOIN account_types at ON a.account_type_id = at.account_type_id
JOIN currencies cu ON a.currency_id = cu.currency_id
GROUP BY at.name, cu.code;

-- 2. Несие мерзімін өткізіп алғандар
SELECT 
    c.full_name,
    c.phone,
    l.loan_id,
    l.principal_amount,
    l.due_date,
    l.status
FROM loans l
JOIN clients c ON l.client_id = c.client_id
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id
WHERE l.status = 'OVERDUE' OR lp.is_overdue = TRUE;

-- 3. Транзакциялар көлемі
SELECT 
    tt.name AS transaction_type,
    cu.code AS currency,
    COUNT(t.transaction_id) AS tx_count,
    SUM(t.amount) AS total_volume
FROM transactions t
JOIN transaction_types tt ON t.transaction_type_id = tt.transaction_type_id
JOIN currencies cu ON t.currency_id = cu.currency_id
GROUP BY tt.name, cu.code
ORDER BY total_volume DESC;

-- 4. Филиалдық белсенділік
SELECT 
    b.name AS branch_name,
    b.city,
    COUNT(DISTINCT c.client_id) AS clients_count,
    COUNT(DISTINCT a.account_id) AS accounts_count,
    COUNT(t.transaction_id) AS transactions_count,
    COALESCE(SUM(t.amount), 0) AS total_tx_amount
FROM branches b
LEFT JOIN clients c ON b.branch_id = c.branch_id
LEFT JOIN accounts a ON b.branch_id = a.branch_id
LEFT JOIN transactions t ON a.account_id = t.account_id
GROUP BY b.branch_id, b.name, b.city
ORDER BY transactions_count DESC;

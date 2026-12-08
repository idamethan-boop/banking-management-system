INSERT INTO currencies (code, name, symbol) VALUES
('KZT', 'Kazakhstani Tenge', '₸'),
('USD', 'US Dollar', '$'),
('EUR', 'Euro', '€');

INSERT INTO branches (name, city, address, phone) VALUES
('Almaty Central', 'Almaty', 'Abay Ave 52', '+77273000101'),
('Astana Esil', 'Astana', 'Mangilik El 18', '+77172000202'),
('Shymkent Main', 'Shymkent', 'Tauke Khan 25', '+77252000303');

INSERT INTO account_types (name, description) VALUES
('Current Account', 'Ағымдағы есепшот'),
('Card Account', 'Карталық шот'),
('Savings Account', 'Жинақ шоты');

INSERT INTO clients (branch_id, full_name, iin, phone, email, status) VALUES
(1, 'Aida Serikbay', '990101300111', '+77011110001', 'aida@example.com', 'ACTIVE'),
(1, 'Dias Nurlanov', '980202400222', '+77011110002', 'dias@example.com', 'ACTIVE'),
(2, 'Madina Tolegen', '000303400333', '+77011110003', 'madina@example.com', 'ACTIVE'),
(2, 'Arman Kairatov', '950404300444', '+77011110004', 'arman@example.com', 'ACTIVE'),
(3, 'Zhanel Akhmet', '010505400555', '+77011110005', 'zhanel@example.com', 'ACTIVE');

INSERT INTO accounts (client_id, branch_id, account_type_id, currency_id, iban, balance, opened_at, status) VALUES
(1, 1, 2, 1, 'KZ01BANK000000000001', 450000.00, '2026-01-10', 'ACTIVE'),
(2, 1, 2, 1, 'KZ01BANK000000000002', 120000.00, '2026-02-15', 'ACTIVE'),
(3, 2, 1, 1, 'KZ01BANK000000000003', 850000.00, '2026-01-20', 'ACTIVE'),
(4, 2, 2, 2, 'KZ01BANK000000000004', 2500.00, '2026-03-01', 'ACTIVE'),
(5, 3, 2, 1, 'KZ01BANK000000000005', 310000.00, '2026-02-05', 'ACTIVE');

INSERT INTO cards (account_id, card_number, expiry_date, card_type, daily_limit, status) VALUES
(1, '4400430100001111', '2029-12-31', 'DEBIT', 500000.00, 'ACTIVE'),
(2, '4400430100002222', '2028-10-31', 'DEBIT', 300000.00, 'ACTIVE'),
(4, '5169490100003333', '2029-06-30', 'CREDIT', 5000.00, 'ACTIVE'),
(5, '4400430100004444', '2028-08-31', 'DEBIT', 400000.00, 'ACTIVE');

INSERT INTO transaction_types (code, name) VALUES
('DEPOSIT_IN', 'Шотты толықтыру'),
('WITHDRAW', 'Қолма-қол ақша алу'),
('P2P_OUT', 'P2P аударым (шығыс)'),
('P2P_IN', 'P2P аударым (кіріс)'),
('LOAN_PAY', 'Несие төлемі'),
('SERVICE_PAY', 'Қызмет ақысын төлеу'),
('FEE', 'Комиссия ұстау');

INSERT INTO transactions (account_id, card_id, transaction_type_id, currency_id, amount, description) VALUES
(1, 1, 1, 1, 500000.00, 'Бастапқы толықтыру'),
(1, 1, 3, 1, 50000.00, 'P2P аударым Dias-қа'),
(2, 2, 4, 1, 50000.00, 'P2P аударым Aida-дан'),
(3, NULL, 1, 1, 850000.00, 'Кәсіпкерлік шот түсімі'),
(4, 3, 1, 2, 2500.00, 'USD шотты толықтыру'),
(5, 4, 5, 1, 75000.00, 'Несие бойынша төлем');

INSERT INTO transfers (from_account_id, to_account_id, currency_id, amount, commission, transaction_id, status) VALUES
(1, 2, 1, 50000.00, 0.00, 2, 'COMPLETED'),
(3, 5, 1, 100000.00, 500.00, 4, 'COMPLETED');

INSERT INTO loans (client_id, account_id, branch_id, currency_id, principal_amount, interest_rate, term_months, start_date, due_date, status) VALUES
(2, 2, 1, 1, 600000.00, 18.00, 12, '2026-01-15', '2027-01-15', 'OVERDUE'),
(5, 5, 3, 1, 900000.00, 16.50, 24, '2026-02-01', '2028-02-01', 'ACTIVE');

INSERT INTO loan_payments (loan_id, transaction_id, amount_paid, principal_part, interest_part, payment_date, is_overdue) VALUES
(1, NULL, 55000.00, 46000.00, 9000.00, '2026-03-20', TRUE),
(2, 6, 75000.00, 58000.00, 17000.00, '2026-03-01', FALSE);

INSERT INTO deposit_types (name, interest_rate, min_term_months, is_withdrawable) VALUES
('Жинақтаушы', 15.50, 12, FALSE),
('Икемді', 13.00, 6, TRUE);

INSERT INTO deposits (client_id, account_id, deposit_type_id, branch_id, currency_id, amount, accrued_interest, opened_at, status) VALUES
(1, 1, 2, 1, 1, 300000.00, 19500.00, '2026-01-10', 'ACTIVE'),
(3, 3, 1, 2, 1, 1000000.00, 77500.00, '2026-02-01', 'ACTIVE');

INSERT INTO fees (account_id, transaction_id, fee_type, amount) VALUES
(3, 4, 'TRANSFER_FEE', 500.00),
(2, NULL, 'SMS_NOTIFICATION', 300.00);

INSERT INTO payments (account_id, card_id, currency_id, provider_name, recipient_ref, amount, status) VALUES
(1, 1, 1, 'Kcell / Activ', '77011110001', 5000.00, 'PAID'),
(5, 4, 1, 'Almaty Su', 'LS-984321', 8200.00, 'PAID');

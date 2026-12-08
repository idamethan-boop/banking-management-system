CREATE TABLE currencies (
    currency_id SERIAL PRIMARY KEY,
    code VARCHAR(3) NOT NULL UNIQUE,
    name VARCHAR(50) NOT NULL,
    symbol VARCHAR(10) NOT NULL
);

CREATE TABLE branches (
    branch_id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    city VARCHAR(80) NOT NULL,
    address VARCHAR(200) NOT NULL,
    phone VARCHAR(30)
);

CREATE TABLE account_types (
    account_type_id SERIAL PRIMARY KEY,
    name VARCHAR(60) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    branch_id INT REFERENCES branches(branch_id),
    full_name VARCHAR(150) NOT NULL,
    iin VARCHAR(12) NOT NULL UNIQUE,
    phone VARCHAR(30),
    email VARCHAR(120) UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id),
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    account_type_id INT NOT NULL REFERENCES account_types(account_type_id),
    currency_id INT NOT NULL REFERENCES currencies(currency_id),
    iban VARCHAR(34) NOT NULL UNIQUE,
    balance NUMERIC(18, 2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0),
    opened_at DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE cards (
    card_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES accounts(account_id),
    card_number VARCHAR(19) NOT NULL UNIQUE,
    expiry_date DATE NOT NULL,
    card_type VARCHAR(20) NOT NULL,
    daily_limit NUMERIC(18, 2) NOT NULL DEFAULT 500000.00,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE transaction_types (
    transaction_type_id SERIAL PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(80) NOT NULL
);

CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES accounts(account_id),
    card_id INT REFERENCES cards(card_id),
    transaction_type_id INT NOT NULL REFERENCES transaction_types(transaction_type_id),
    currency_id INT NOT NULL REFERENCES currencies(currency_id),
    amount NUMERIC(18, 2) NOT NULL CHECK (amount > 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR(255)
);

CREATE TABLE transfers (
    transfer_id SERIAL PRIMARY KEY,
    from_account_id INT NOT NULL REFERENCES accounts(account_id),
    to_account_id INT NOT NULL REFERENCES accounts(account_id),
    currency_id INT NOT NULL REFERENCES currencies(currency_id),
    amount NUMERIC(18, 2) NOT NULL CHECK (amount > 0),
    commission NUMERIC(18, 2) NOT NULL DEFAULT 0.00 CHECK (commission >= 0),
    transaction_id INT REFERENCES transactions(transaction_id),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'COMPLETED',
    CHECK (from_account_id <> to_account_id)
);

CREATE TABLE loans (
    loan_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id),
    account_id INT NOT NULL REFERENCES accounts(account_id),
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    currency_id INT NOT NULL REFERENCES currencies(currency_id),
    principal_amount NUMERIC(18, 2) NOT NULL CHECK (principal_amount > 0),
    interest_rate NUMERIC(5, 2) NOT NULL CHECK (interest_rate >= 0),
    term_months INT NOT NULL CHECK (term_months > 0),
    start_date DATE NOT NULL,
    due_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE loan_payments (
    payment_id SERIAL PRIMARY KEY,
    loan_id INT NOT NULL REFERENCES loans(loan_id),
    transaction_id INT REFERENCES transactions(transaction_id),
    amount_paid NUMERIC(18, 2) NOT NULL CHECK (amount_paid > 0),
    principal_part NUMERIC(18, 2) NOT NULL DEFAULT 0.00,
    interest_part NUMERIC(18, 2) NOT NULL DEFAULT 0.00,
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    is_overdue BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE deposit_types (
    deposit_type_id SERIAL PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    interest_rate NUMERIC(5, 2) NOT NULL CHECK (interest_rate >= 0),
    min_term_months INT NOT NULL CHECK (min_term_months > 0),
    is_withdrawable BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE deposits (
    deposit_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(client_id),
    account_id INT NOT NULL REFERENCES accounts(account_id),
    deposit_type_id INT NOT NULL REFERENCES deposit_types(deposit_type_id),
    branch_id INT NOT NULL REFERENCES branches(branch_id),
    currency_id INT NOT NULL REFERENCES currencies(currency_id),
    amount NUMERIC(18, 2) NOT NULL CHECK (amount > 0),
    accrued_interest NUMERIC(18, 2) NOT NULL DEFAULT 0.00,
    opened_at DATE NOT NULL DEFAULT CURRENT_DATE,
    closed_at DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE fees (
    fee_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES accounts(account_id),
    transaction_id INT REFERENCES transactions(transaction_id),
    fee_type VARCHAR(60) NOT NULL,
    amount NUMERIC(18, 2) NOT NULL CHECK (amount >= 0),
    charged_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL REFERENCES accounts(account_id),
    card_id INT REFERENCES cards(card_id),
    currency_id INT NOT NULL REFERENCES currencies(currency_id),
    provider_name VARCHAR(120) NOT NULL,
    recipient_ref VARCHAR(120) NOT NULL,
    amount NUMERIC(18, 2) NOT NULL CHECK (amount > 0),
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'PAID'
);

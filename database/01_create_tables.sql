CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(254) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    afm VARCHAR(9),
    birth_date DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_users
        PRIMARY KEY (id),

    CONSTRAINT uq_users_email
        UNIQUE (email),

    CONSTRAINT chk_users_afm
        CHECK (afm ~ '^[0-9]{9}$')
);

CREATE TABLE user_settings (
    user_id BIGINT,
    language VARCHAR(2) NOT NULL DEFAULT 'el',
    theme VARCHAR(10) NOT NULL DEFAULT 'light',
    tax_notifications BOOLEAN NOT NULL DEFAULT TRUE,
    efka_notifications BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_user_settings
        PRIMARY KEY (user_id),

    CONSTRAINT fk_user_settings_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE,

    CONSTRAINT chk_user_settings_language
        CHECK (language IN ('el', 'en')),

    CONSTRAINT chk_user_settings_theme
        CHECK (theme IN ('light', 'dark'))
);

CREATE TABLE platforms (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_platforms
        PRIMARY KEY (id),

    CONSTRAINT uq_platforms_name
        UNIQUE (name),

    CONSTRAINT chk_platforms_name
        CHECK (TRIM(name) <> '')
);

CREATE TABLE income_entries (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    user_id BIGINT NOT NULL,
    platform_id BIGINT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    platform_earnings NUMERIC(12,2) NOT NULL,
    electronic_tips NUMERIC(12,2) NOT NULL DEFAULT 0,
    cash_tips NUMERIC(12,2) NOT NULL DEFAULT 0,
    working_hours NUMERIC(6,2),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_income_entries
        PRIMARY KEY (id),

    CONSTRAINT fk_income_entries_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_income_entries_platform
        FOREIGN KEY (platform_id)
        REFERENCES platforms(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_income_entries_dates
        CHECK (end_date >= start_date),

    CONSTRAINT chk_income_entries_earnings
        CHECK (platform_earnings >= 0),

    CONSTRAINT chk_income_entries_electronic_tips
        CHECK (electronic_tips >= 0),

    CONSTRAINT chk_income_entries_cash_tips
        CHECK (cash_tips >= 0),

    CONSTRAINT chk_income_entries_tips_limit
        CHECK (electronic_tips <= platform_earnings),

    CONSTRAINT chk_income_entries_working_hours
        CHECK (working_hours > 0)
);

CREATE TABLE expense_categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    code VARCHAR(50) NOT NULL,
    name_el VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_expense_categories
        PRIMARY KEY (id),

    CONSTRAINT uq_expense_categories_code
        UNIQUE (code),

    CONSTRAINT chk_expense_categories_code
        CHECK (TRIM(code) <> ''),

    CONSTRAINT chk_expense_categories_name_el
        CHECK (TRIM(name_el) <> ''),

    CONSTRAINT chk_expense_categories_name_en
        CHECK (TRIM(name_en) <> '')
);

CREATE TABLE expenses (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    user_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    expense_date DATE NOT NULL,
    total_amount NUMERIC(12,2) NOT NULL,
    vat_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
    deductible_vat NUMERIC(12,2) NOT NULL DEFAULT 0,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_expenses
        PRIMARY KEY (id),

    CONSTRAINT fk_expenses_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_expenses_category
        FOREIGN KEY (category_id)
        REFERENCES expense_categories(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_expenses_total_amount
        CHECK (total_amount > 0),

    CONSTRAINT chk_expenses_vat_amount
        CHECK (vat_amount >= 0),

    CONSTRAINT chk_expenses_vat_limit
        CHECK (vat_amount <= total_amount),

    CONSTRAINT chk_expenses_deductible_vat
        CHECK (deductible_vat >= 0),

    CONSTRAINT chk_expenses_deductible_vat_limit
        CHECK (deductible_vat <= vat_amount)
);

ALTER TABLE expenses
ADD CONSTRAINT uq_expenses_id_user
    UNIQUE (id, user_id);

 CREATE TABLE invoices (
     id BIGINT GENERATED ALWAYS AS IDENTITY,
     user_id BIGINT NOT NULL,
     expense_id BIGINT,
     invoice_number VARCHAR(100),
     supplier_name VARCHAR(150),
     supplier_afm VARCHAR(9),
     issue_date DATE,
     file_name VARCHAR(255) NOT NULL,
     storage_key VARCHAR(500) NOT NULL,
     file_type VARCHAR(50) NOT NULL,
     file_size BIGINT NOT NULL,
     ocr_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
     ocr_data JSONB,
     uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
     confirmed_at TIMESTAMPTZ,

     CONSTRAINT pk_invoices
         PRIMARY KEY (id),

     CONSTRAINT fk_invoices_user
         FOREIGN KEY (user_id)
         REFERENCES users(id)
         ON DELETE RESTRICT,

     CONSTRAINT fk_invoices_expense_user
         FOREIGN KEY (expense_id, user_id)
         REFERENCES expenses(id, user_id)
         ON DELETE RESTRICT,

     CONSTRAINT uq_invoices_expense
         UNIQUE (expense_id),

     CONSTRAINT uq_invoices_storage_key
         UNIQUE (storage_key),

     CONSTRAINT uq_invoices_id_user
         UNIQUE (id, user_id),

     CONSTRAINT chk_invoices_supplier_afm
         CHECK (supplier_afm ~ '^[0-9]{9}$'),

     CONSTRAINT chk_invoices_file_size
         CHECK (file_size > 0),

     CONSTRAINT chk_invoices_file_type
         CHECK (file_type IN (
             'image/jpeg',
             'image/png',
             'application/pdf'
         )),

     CONSTRAINT chk_invoices_ocr_status
         CHECK (ocr_status IN (
             'PENDING',
             'PROCESSING',
             'COMPLETED',
             'FAILED'
         )),

     CONSTRAINT chk_invoices_confirmation
         CHECK (
             confirmed_at IS NULL
             OR (
                 issue_date IS NOT NULL
                 AND expense_id IS NOT NULL
             )
         )
 );

 CREATE TABLE tax_profiles (
     id BIGINT GENERATED ALWAYS AS IDENTITY,
     user_id BIGINT NOT NULL,
     tax_year SMALLINT NOT NULL,
     business_start_date DATE NOT NULL,
     vat_status VARCHAR(20) NOT NULL,
     vat_rate NUMERIC(5,2),
     is_employed BOOLEAN NOT NULL DEFAULT FALSE,
     employment_income NUMERIC(12,2) NOT NULL DEFAULT 0,
     dependent_children SMALLINT NOT NULL DEFAULT 0,
     created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
     updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

     CONSTRAINT pk_tax_profiles
         PRIMARY KEY (id),

     CONSTRAINT fk_tax_profiles_user
         FOREIGN KEY (user_id)
         REFERENCES users(id)
         ON DELETE RESTRICT,

     CONSTRAINT uq_tax_profiles_user_year
         UNIQUE (user_id, tax_year),

     CONSTRAINT chk_tax_profiles_year
         CHECK (tax_year > 0),

     CONSTRAINT chk_tax_profiles_vat_status
         CHECK (vat_status IN ('STANDARD', 'EXEMPT')),

     CONSTRAINT chk_tax_profiles_vat_rate
         CHECK (vat_rate BETWEEN 0 AND 100),

     CONSTRAINT chk_tax_profiles_employment_income
         CHECK (employment_income >= 0),

     CONSTRAINT chk_tax_profiles_children
         CHECK (dependent_children >= 0),

     CONSTRAINT chk_tax_profiles_employment_status
         CHECK (is_employed OR employment_income = 0),

     CONSTRAINT chk_tax_profiles_vat_consistency
         CHECK (
             (vat_status = 'EXEMPT' AND vat_rate IS NULL)
             OR
             (vat_status = 'STANDARD' AND vat_rate IS NOT NULL)
         )
 );

 CREATE TABLE tax_obligations (
     id BIGINT GENERATED ALWAYS AS IDENTITY,
     tax_profile_id BIGINT NOT NULL,
     obligation_type VARCHAR(30) NOT NULL,
     period_start DATE NOT NULL,
     period_end DATE NOT NULL,
     estimated_amount NUMERIC(12,2) NOT NULL DEFAULT 0,
     confirmed_amount NUMERIC(12,2),
     due_date DATE,
     created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
     updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

     CONSTRAINT pk_tax_obligations
         PRIMARY KEY (id),

     CONSTRAINT fk_tax_obligations_profile
         FOREIGN KEY (tax_profile_id)
         REFERENCES tax_profiles(id)
         ON DELETE RESTRICT,

     CONSTRAINT chk_tax_obligations_type
         CHECK (obligation_type IN (
             'VAT',
             'INCOME_TAX',
             'ADVANCE_TAX',
             'EFKA'
         )),

     CONSTRAINT chk_tax_obligations_period
         CHECK (period_end >= period_start),

     CONSTRAINT chk_tax_obligations_estimated
         CHECK (estimated_amount >= 0),

     CONSTRAINT chk_tax_obligations_confirmed
         CHECK (confirmed_amount >= 0),

     CONSTRAINT uq_tax_obligations_period
         UNIQUE (
             tax_profile_id,
             obligation_type,
             period_start,
             period_end
         )
 );

 CREATE TABLE tax_payments (
     id BIGINT GENERATED ALWAYS AS IDENTITY,
     tax_obligation_id BIGINT NOT NULL,
     expense_id BIGINT,
     amount NUMERIC(12,2) NOT NULL,
     payment_date DATE NOT NULL,
     notes TEXT,
     created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

     CONSTRAINT pk_tax_payments
         PRIMARY KEY (id),

     CONSTRAINT fk_tax_payments_obligation
         FOREIGN KEY (tax_obligation_id)
         REFERENCES tax_obligations(id)
         ON DELETE RESTRICT,

     CONSTRAINT fk_tax_payments_expense
         FOREIGN KEY (expense_id)
         REFERENCES expenses(id)
         ON DELETE RESTRICT,

     CONSTRAINT uq_tax_payments_expense
         UNIQUE (expense_id),

     CONSTRAINT chk_tax_payments_amount
         CHECK (amount > 0)
 );

 CREATE TABLE notifications (
     id BIGINT GENERATED ALWAYS AS IDENTITY,
     user_id BIGINT NOT NULL,
     tax_obligation_id BIGINT,
     invoice_id BIGINT,
     notification_type VARCHAR(50) NOT NULL,
     title VARCHAR(150) NOT NULL,
     message TEXT NOT NULL,
     scheduled_at TIMESTAMPTZ NOT NULL,
     sent_at TIMESTAMPTZ,
     read_at TIMESTAMPTZ,
     cancelled_at TIMESTAMPTZ,
     created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

     CONSTRAINT pk_notifications
         PRIMARY KEY (id),

     CONSTRAINT fk_notifications_user
         FOREIGN KEY (user_id)
         REFERENCES users(id)
         ON DELETE CASCADE,

     CONSTRAINT fk_notifications_obligation
         FOREIGN KEY (tax_obligation_id)
         REFERENCES tax_obligations(id)
         ON DELETE CASCADE,

     CONSTRAINT fk_notifications_invoice_user
         FOREIGN KEY (invoice_id, user_id)
         REFERENCES invoices(id, user_id)
         ON DELETE CASCADE,

     CONSTRAINT chk_notifications_type
         CHECK (notification_type IN (
             'VAT_REMINDER',
             'EFKA_REMINDER',
             'INCOME_TAX_REMINDER',
             'ADVANCE_TAX_REMINDER',
             'OVERDUE_PAYMENT',
             'INVOICE_PROCESSED',
             'INVOICE_FAILED',
             'SYSTEM'
         )),

     CONSTRAINT chk_notifications_title
         CHECK (TRIM(title) <> ''),

     CONSTRAINT chk_notifications_message
         CHECK (TRIM(message) <> ''),

     CONSTRAINT chk_notifications_reference
         CHECK (
             tax_obligation_id IS NULL
             OR invoice_id IS NULL
         ),

     CONSTRAINT chk_notifications_read
         CHECK (
             read_at IS NULL
             OR (
                 sent_at IS NOT NULL
                 AND read_at >= sent_at
             )
         ),

     CONSTRAINT chk_notifications_cancelled
         CHECK (
             cancelled_at IS NULL
             OR sent_at IS NULL
         )
 );
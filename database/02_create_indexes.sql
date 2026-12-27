-- ==========================================
-- Income Entries Indexes
-- ==========================================

CREATE INDEX idx_income_entries_user_start_date
ON income_entries (user_id, start_date);

CREATE INDEX idx_income_entries_user_platform_date
ON income_entries (user_id, platform_id, start_date);


-- ==========================================
-- Expenses Indexes
-- ==========================================

CREATE INDEX idx_expenses_user_date
ON expenses (user_id, expense_date);

CREATE INDEX idx_expenses_user_category_date
ON expenses (user_id, category_id, expense_date);


-- ==========================================
-- Invoices Indexes
-- ==========================================

CREATE INDEX idx_invoices_user_issue_date
ON invoices (user_id, issue_date);

CREATE INDEX idx_notifications_unread
ON notifications (user_id, sent_at DESC)
WHERE read_at IS NULL
AND sent_at IS NOT NULL
AND cancelled_at IS NULL;

CREATE UNIQUE INDEX uq_platforms_name_normalized
ON platforms (LOWER(TRIM(name)));

CREATE UNIQUE INDEX uq_users_email_normalized
ON users (LOWER(TRIM(email)));

CREATE UNIQUE INDEX uq_expense_categories_code_normalized
ON expense_categories (UPPER(TRIM(code)));

CREATE INDEX idx_tax_payments_obligation_date
ON tax_payments (tax_obligation_id, payment_date);
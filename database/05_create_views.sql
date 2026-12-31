-- ==========================================
-- View: Income Details
-- ==========================================

CREATE OR REPLACE VIEW vw_income_details AS
SELECT
    i.id AS income_id,
    i.user_id,
    i.platform_id,
    p.name AS platform_name,
    i.start_date,
    i.end_date,
    i.platform_earnings,
    i.electronic_tips,
    i.cash_tips,
    i.working_hours,

    i.platform_earnings - i.electronic_tips
        AS base_earnings,

    i.electronic_tips + i.cash_tips
        AS total_tips,

    i.platform_earnings + i.cash_tips
        AS total_earnings,

    ROUND(
        (i.platform_earnings + i.cash_tips)
        / NULLIF(i.working_hours, 0),
        2
    ) AS gross_hourly_earnings,

    i.notes,
    i.created_at,
    i.updated_at

FROM income_entries i
JOIN platforms p
    ON i.platform_id = p.id;

-- ==========================================
-- View: Expense Details
-- ==========================================

CREATE OR REPLACE VIEW vw_expense_details AS
SELECT
    e.id AS expense_id,
    e.user_id,
    e.category_id,
    ec.code AS category_code,
    ec.name_el AS category_name_el,
    ec.name_en AS category_name_en,
    e.expense_date,
    e.total_amount,
    e.vat_amount,
    e.deductible_vat,

    e.total_amount - e.vat_amount
        AS net_amount,

    e.vat_amount - e.deductible_vat
        AS non_deductible_vat,

    e.total_amount - e.deductible_vat
        AS effective_expense,

    i.id AS invoice_id,
    i.invoice_number,
    i.supplier_name,

    CASE
        WHEN i.id IS NOT NULL THEN TRUE
        ELSE FALSE
    END AS has_invoice,

    e.description,
    e.created_at,
    e.updated_at

FROM expenses e

JOIN expense_categories ec
    ON e.category_id = ec.id

LEFT JOIN invoices i
    ON e.id = i.expense_id
    AND e.user_id = i.user_id;

-- ==========================================
-- View: Monthly Income
-- ==========================================

CREATE OR REPLACE VIEW vw_monthly_income AS
SELECT
    user_id,

    DATE_TRUNC('month', end_date)::DATE
        AS income_month,

    COUNT(*) AS total_entries,

    SUM(platform_earnings) AS total_platform_earnings,

    SUM(base_earnings) AS total_base_earnings,

    SUM(electronic_tips) AS total_electronic_tips,

    SUM(cash_tips) AS total_cash_tips,

    SUM(total_tips) AS total_tips,

    SUM(total_earnings) AS total_earnings,

    SUM(working_hours) AS total_recorded_hours,

    COUNT(working_hours) AS entries_with_hours,

    ROUND(
        SUM(total_earnings)
            FILTER (WHERE working_hours IS NOT NULL)
        / NULLIF(SUM(working_hours), 0),
        2
    ) AS gross_hourly_earnings

FROM vw_income_details

GROUP BY
    user_id,
    DATE_TRUNC('month', end_date)::DATE;

-- ==========================================
-- View: Monthly Expenses
-- ==========================================

CREATE OR REPLACE VIEW vw_monthly_expenses AS
SELECT
    user_id,

    DATE_TRUNC('month', expense_date)::DATE
        AS expense_month,

    COUNT(*) AS total_entries,

    SUM(total_amount) AS total_expenses,

    SUM(net_amount) AS total_net_amount,

    SUM(vat_amount) AS total_vat,

    SUM(deductible_vat) AS total_deductible_vat,

    SUM(non_deductible_vat)
        AS total_non_deductible_vat,

    SUM(effective_expense)
        AS total_effective_expenses,

    SUM(
        CASE
            WHEN category_code = 'FUEL'
            THEN effective_expense
            ELSE 0
        END
    ) AS total_fuel_expenses,

    SUM(
        CASE
            WHEN category_code = 'EFKA'
            THEN effective_expense
            ELSE 0
        END
    ) AS total_efka,

    COUNT(*) FILTER (WHERE has_invoice)
        AS total_invoices

FROM vw_expense_details

GROUP BY
    user_id,
    DATE_TRUNC('month', expense_date)::DATE;

-- ==========================================
-- View: Platform Performance
-- ==========================================

CREATE OR REPLACE VIEW vw_platform_performance AS
SELECT
    user_id,
    platform_id,
    platform_name,

    DATE_TRUNC('month', end_date)::DATE
        AS performance_month,

    COUNT(*) AS total_entries,

    SUM(base_earnings) AS total_base_earnings,

    SUM(electronic_tips) AS total_electronic_tips,

    SUM(cash_tips) AS total_cash_tips,

    SUM(total_tips) AS total_tips,

    SUM(total_earnings) AS total_earnings,

    SUM(working_hours) AS total_recorded_hours,

    COUNT(working_hours) AS entries_with_hours,

    ROUND(
        SUM(total_earnings)
            FILTER (WHERE working_hours IS NOT NULL)
        / NULLIF(SUM(working_hours), 0),
        2
    ) AS gross_hourly_earnings,

    ROUND(
        SUM(total_tips)
            FILTER (WHERE working_hours IS NOT NULL)
        / NULLIF(SUM(working_hours), 0),
        2
    ) AS tips_per_hour,

    ROUND(
        SUM(total_tips) * 100
        / NULLIF(SUM(total_earnings), 0),
        2
    ) AS tips_percentage

FROM vw_income_details

GROUP BY
    user_id,
    platform_id,
    platform_name,
    DATE_TRUNC('month', end_date)::DATE;

-- ==========================================
-- View: Tax Obligation Summary
-- ==========================================

CREATE OR REPLACE VIEW vw_tax_obligation_summary AS

WITH payment_totals AS (
    SELECT
        tax_obligation_id,
        SUM(amount) AS total_paid,
        COUNT(*) AS payment_count,
        MAX(payment_date) AS last_payment_date
    FROM tax_payments
    GROUP BY tax_obligation_id
),

obligation_details AS (
    SELECT
        t.id AS obligation_id,
        tp.user_id,
        tp.tax_year,
        t.obligation_type,
        t.period_start,
        t.period_end,
        t.due_date,
        t.estimated_amount,
        t.confirmed_amount,

        COALESCE(
            t.confirmed_amount,
            t.estimated_amount
        ) AS applicable_amount,

        COALESCE(p.total_paid, 0) AS total_paid,

        COALESCE(p.payment_count, 0) AS payment_count,

        p.last_payment_date

    FROM tax_obligations t

    JOIN tax_profiles tp
        ON t.tax_profile_id = tp.id

    LEFT JOIN payment_totals p
        ON t.id = p.tax_obligation_id
)

SELECT
    obligation_id,
    user_id,
    tax_year,
    obligation_type,
    period_start,
    period_end,
    due_date,
    estimated_amount,
    confirmed_amount,
    applicable_amount,
    total_paid,
    payment_count,
    last_payment_date,

    GREATEST(
        0,
        applicable_amount - total_paid
    ) AS remaining_amount,

    GREATEST(
        0,
        total_paid - applicable_amount
    ) AS overpaid_amount,

    CASE
        WHEN applicable_amount = 0 AND total_paid = 0
            THEN 'NO_BALANCE'

        WHEN total_paid >= applicable_amount
            THEN 'PAID'

        WHEN due_date < CURRENT_DATE
            THEN 'OVERDUE'

        WHEN total_paid > 0
            THEN 'PARTIALLY_PAID'

        ELSE 'UNPAID'
    END AS payment_status,

    CASE
        WHEN confirmed_amount IS NOT NULL
            THEN 'CONFIRMED'
        ELSE 'ESTIMATED'
    END AS amount_status

FROM obligation_details;

-- ==========================================
-- View: Monthly Dashboard
-- ==========================================

CREATE OR REPLACE VIEW vw_monthly_dashboard AS

WITH monthly_summary AS (
    SELECT
        COALESCE(i.user_id, e.user_id)
            AS user_id,

        COALESCE(i.income_month, e.expense_month)
            AS report_month,

        COALESCE(i.total_entries, 0)
            AS income_entries,

        COALESCE(e.total_entries, 0)
            AS expense_entries,

        COALESCE(i.total_platform_earnings, 0)
            AS platform_earnings,

        COALESCE(i.total_base_earnings, 0)
            AS base_earnings,

        COALESCE(i.total_electronic_tips, 0)
            AS electronic_tips,

        COALESCE(i.total_cash_tips, 0)
            AS cash_tips,

        COALESCE(i.total_tips, 0)
            AS total_tips,

        COALESCE(i.total_earnings, 0)
            AS total_earnings,

        i.total_recorded_hours,

        COALESCE(i.entries_with_hours, 0)
            AS entries_with_hours,

        i.gross_hourly_earnings,

        COALESCE(e.total_expenses, 0)
            AS total_expenses,

        COALESCE(e.total_net_amount, 0)
            AS net_expenses,

        COALESCE(e.total_vat, 0)
            AS expense_vat,

        COALESCE(e.total_deductible_vat, 0)
            AS deductible_vat,

        COALESCE(e.total_non_deductible_vat, 0)
            AS non_deductible_vat,

        COALESCE(e.total_effective_expenses, 0)
            AS effective_expenses,

        COALESCE(e.total_fuel_expenses, 0)
            AS fuel_expenses,

        COALESCE(e.total_efka, 0)
            AS efka_expenses,

        COALESCE(e.total_invoices, 0)
            AS total_invoices

    FROM vw_monthly_income i

    FULL OUTER JOIN vw_monthly_expenses e
        ON i.user_id = e.user_id
        AND i.income_month = e.expense_month
)

SELECT
    ms.*,

    total_earnings - effective_expenses
        AS operating_profit,

    CASE
        WHEN income_entries > 0
            AND income_entries = entries_with_hours
        THEN ROUND(
            (total_earnings - effective_expenses)
            / NULLIF(total_recorded_hours, 0),
            2
        )
        ELSE NULL
    END AS operating_profit_per_hour,

    ROUND(
        effective_expenses * 100
        / NULLIF(total_earnings, 0),
        2
    ) AS expense_percentage,

    ROUND(
        (total_earnings - effective_expenses) * 100
        / NULLIF(total_earnings, 0),
        2
    ) AS profit_margin,

    CASE
        WHEN total_earnings > effective_expenses
            THEN 'PROFIT'
        WHEN total_earnings < effective_expenses
            THEN 'LOSS'
        ELSE 'BREAK_EVEN'
    END AS financial_status

FROM monthly_summary ms;

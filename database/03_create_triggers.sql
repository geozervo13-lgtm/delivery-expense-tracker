CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- User Settings
CREATE TRIGGER trg_user_settings_updated_at
BEFORE UPDATE ON user_settings
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Income Entries
CREATE TRIGGER trg_income_entries_updated_at
BEFORE UPDATE ON income_entries
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Expenses
CREATE TRIGGER trg_expenses_updated_at
BEFORE UPDATE ON expenses
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Tax Profiles
CREATE TRIGGER trg_tax_profiles_updated_at
BEFORE UPDATE ON tax_profiles
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Tax Obligations
CREATE TRIGGER trg_tax_obligations_updated_at
BEFORE UPDATE ON tax_obligations
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE OR REPLACE FUNCTION create_default_user_settings()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO user_settings (user_id)
    VALUES (NEW.id);

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_users_create_settings
AFTER INSERT ON users
FOR EACH ROW
EXECUTE FUNCTION create_default_user_settings();

-- ==========================================
-- Function: Validate tax payment ownership
-- ==========================================

CREATE OR REPLACE FUNCTION validate_tax_payment_owner()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    obligation_user_id BIGINT;
    expense_user_id BIGINT;
BEGIN
    IF NEW.expense_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT tp.user_id
    INTO obligation_user_id
    FROM tax_obligations t
    JOIN tax_profiles tp
        ON t.tax_profile_id = tp.id
    WHERE t.id = NEW.tax_obligation_id;

    SELECT e.user_id
    INTO expense_user_id
    FROM expenses e
    WHERE e.id = NEW.expense_id;

    IF obligation_user_id IS DISTINCT FROM expense_user_id THEN
        RAISE EXCEPTION
            'Tax obligation and expense must belong to the same user';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_tax_payment_owner
BEFORE INSERT OR UPDATE ON tax_payments
FOR EACH ROW
EXECUTE FUNCTION validate_tax_payment_owner();

-- ==========================================
-- Function: Validate EFKA payments
-- ==========================================

CREATE OR REPLACE FUNCTION validate_efka_payment()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    obligation_type_value VARCHAR(30);
    expense_category_code VARCHAR(50);
    expense_amount NUMERIC(12,2);
BEGIN
    SELECT t.obligation_type
    INTO obligation_type_value
    FROM tax_obligations t
    WHERE t.id = NEW.tax_obligation_id;

    IF obligation_type_value = 'EFKA' THEN

        IF NEW.expense_id IS NULL THEN
            RAISE EXCEPTION
                'EFKA payments must reference an expense';
        END IF;

        SELECT ec.code, e.total_amount
        INTO expense_category_code, expense_amount
        FROM expenses e
        JOIN expense_categories ec
            ON e.category_id = ec.id
        WHERE e.id = NEW.expense_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION
                'The referenced expense does not exist';
        END IF;

        IF expense_category_code <> 'EFKA' THEN
            RAISE EXCEPTION
                'Expense category must be EFKA';
        END IF;

        IF expense_amount <> NEW.amount THEN
            RAISE EXCEPTION
                'Payment amount must match the expense amount';
        END IF;

    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_efka_payment
BEFORE INSERT OR UPDATE ON tax_payments
FOR EACH ROW
EXECUTE FUNCTION validate_efka_payment();

-- ==========================================
-- Function: Validate notification ownership
-- ==========================================

CREATE OR REPLACE FUNCTION validate_notification_owner()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.tax_obligation_id IS NOT NULL THEN

        IF NOT EXISTS (
            SELECT 1
            FROM tax_obligations t
            JOIN tax_profiles tp
                ON t.tax_profile_id = tp.id
            WHERE t.id = NEW.tax_obligation_id
              AND tp.user_id = NEW.user_id
        ) THEN
            RAISE EXCEPTION
                'Tax obligation does not belong to the notification recipient';
        END IF;

    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_notification_owner
BEFORE INSERT OR UPDATE ON notifications
FOR EACH ROW
EXECUTE FUNCTION validate_notification_owner();

-- ==========================================
-- Function: Cancel paid obligation reminders
-- ==========================================

CREATE OR REPLACE FUNCTION cancel_paid_obligation_reminders()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    obligation_amount NUMERIC;
    total_paid NUMERIC;
BEGIN
    SELECT COALESCE(
        t.confirmed_amount,
        t.estimated_amount
    )
    INTO obligation_amount
    FROM tax_obligations t
    WHERE t.id = NEW.tax_obligation_id
    FOR NO KEY UPDATE;

    SELECT COALESCE(SUM(p.amount), 0)
    INTO total_paid
    FROM tax_payments p
    WHERE p.tax_obligation_id = NEW.tax_obligation_id;

    IF total_paid >= obligation_amount THEN

        UPDATE notifications
        SET cancelled_at = CURRENT_TIMESTAMP
        WHERE tax_obligation_id = NEW.tax_obligation_id
          AND sent_at IS NULL
          AND cancelled_at IS NULL;

    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_cancel_paid_obligation_reminders
AFTER INSERT OR UPDATE ON tax_payments
FOR EACH ROW
EXECUTE FUNCTION cancel_paid_obligation_reminders();

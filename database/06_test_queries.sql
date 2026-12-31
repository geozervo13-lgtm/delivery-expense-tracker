-- Delivery Expense Tracker | PostgreSQL integration tests
-- Run scripts 01-05 first. Select this entire file and execute once (Cmd+Enter).
-- A single DO statement. The inner exception block rolls back fixtures on success.
-- Any failed check stops the statement with its name. Identity counters may advance.
DO $tests$
DECLARE
    tag text := gen_random_uuid()::text;
    u bigint; other_user bigint; platform bigint; fuel bigint; efka bigint;
    profile bigint; debt bigint; insurance bigint; reminder bigint;
    receipt bigint; item bigint; other_item bigint;
    month_start date := DATE '2026-03-01';
    stage text := 'Seed data';
    passed int := 0;
    rejected boolean;
BEGIN
  BEGIN
    SELECT id INTO STRICT platform FROM platforms WHERE name = 'efood';
    SELECT id INTO STRICT fuel FROM expense_categories WHERE code = 'FUEL';
    SELECT id INTO STRICT efka FROM expense_categories WHERE code = 'EFKA';
    IF (SELECT count(*) FROM platforms WHERE name IN ('efood','Wolt','BOX')) <> 3
       OR (SELECT count(*) FROM expense_categories WHERE code IN
       ('FUEL','MAINTENANCE','SPARE_PARTS','TIRES','INSURANCE','EQUIPMENT',
        'TELECOMMUNICATIONS','ACCOUNTANT','EFKA','OTHER')) <> 10
    THEN RAISE EXCEPTION 'Missing reference data'; END IF;
    passed := passed+1;

    stage := 'User defaults';
    INSERT INTO users(first_name,last_name,email,password_hash,phone_number)
    VALUES ('Test','One',tag||'@example.invalid','disabled','0000000000') RETURNING id INTO u;
    INSERT INTO users(first_name,last_name,email,password_hash,phone_number)
    VALUES ('Test','Two','b'||tag||'@example.invalid','disabled','0000000001') RETURNING id INTO other_user;
    IF NOT EXISTS (SELECT FROM user_settings WHERE user_id=u AND language='el'
                   AND theme='light' AND tax_notifications AND efka_notifications)
    THEN RAISE EXCEPTION 'Default settings missing'; END IF;
    passed := passed+1;

    stage := 'Timestamp trigger';
    UPDATE users SET updated_at='2000-01-01' WHERE id=u;
    IF NOT EXISTS (SELECT FROM users WHERE id=u AND updated_at=CURRENT_TIMESTAMP)
    THEN RAISE EXCEPTION 'updated_at was not refreshed'; END IF;
    passed := passed+1;

    stage := 'Electronic tips constraint';
    rejected := false;
    BEGIN
      INSERT INTO income_entries(user_id,platform_id,start_date,end_date,platform_earnings,electronic_tips)
      VALUES(u,platform,month_start,month_start,10,11);
    EXCEPTION WHEN check_violation THEN rejected := true;
    END;
    IF NOT rejected THEN RAISE EXCEPTION 'Excess tips accepted'; END IF;
    passed := passed+1;

    stage := 'Income and tips';
    INSERT INTO income_entries(user_id,platform_id,start_date,end_date,platform_earnings,electronic_tips,cash_tips,working_hours)
    VALUES (u,platform,month_start,month_start,120,10,5,9),
           (u,platform,month_start+1,month_start+1,75,5,0,1),
           (u,platform,month_start+31,month_start+31,50,0,0,NULL);
    IF NOT EXISTS (SELECT FROM vw_income_details WHERE user_id=u AND start_date=month_start
        AND base_earnings=110 AND total_tips=15 AND total_earnings=125 AND gross_hourly_earnings=13.89)
    THEN RAISE EXCEPTION 'Expected 110 base, 15 tips, 125 total, 13.89/hour'; END IF;
    passed := passed+1;

    stage := 'Monthly income';
    IF NOT EXISTS (SELECT FROM vw_monthly_income WHERE user_id=u AND income_month=month_start
       AND total_earnings=200 AND total_tips=20 AND gross_hourly_earnings=20)
    THEN RAISE EXCEPTION 'Expected 200 over 10 hours'; END IF;
    passed := passed+1;

    stage := 'Platform performance';
    IF NOT EXISTS (SELECT FROM vw_platform_performance WHERE user_id=u AND platform_id=platform
       AND performance_month=month_start AND tips_percentage=10 AND tips_per_hour=2)
    THEN RAISE EXCEPTION 'Expected 10 percent tips and 2/hour'; END IF;
    passed := passed+1;

    stage := 'VAT constraint';
    rejected := false;
    BEGIN
      INSERT INTO expenses(user_id,category_id,expense_date,total_amount,vat_amount,deductible_vat)
      VALUES(u,fuel,month_start,124,24,25);
    EXCEPTION WHEN check_violation THEN rejected := true;
    END;
    IF NOT rejected THEN RAISE EXCEPTION 'Excess deductible VAT accepted'; END IF;
    passed := passed+1;

    stage := 'Invoice and expense';
    INSERT INTO expenses(user_id,category_id,expense_date,total_amount,vat_amount,deductible_vat)
    VALUES(u,fuel,month_start,124,24,12) RETURNING id INTO item;
    INSERT INTO invoices(user_id,expense_id,issue_date,file_name,storage_key,file_type,file_size,confirmed_at)
    VALUES(u,item,month_start,'test.pdf','test/'||tag,'application/pdf',123,NOW())
    RETURNING id INTO receipt;
    IF NOT EXISTS (SELECT FROM vw_expense_details WHERE expense_id=item AND invoice_id=receipt
        AND has_invoice AND net_amount=100 AND non_deductible_vat=12 AND effective_expense=112)
    THEN RAISE EXCEPTION 'Incorrect invoice totals'; END IF;
    passed := passed+1;

    stage := 'Monthly expenses';
    IF NOT EXISTS (SELECT FROM vw_monthly_expenses WHERE user_id=u AND expense_month=month_start
        AND total_invoices=1 AND total_effective_expenses=112 AND total_fuel_expenses=112)
    THEN RAISE EXCEPTION 'Expected one invoice and 112 effective expenses'; END IF;
    passed := passed+1;

    stage := 'Dashboard';
    IF NOT EXISTS (SELECT FROM vw_monthly_dashboard WHERE user_id=u AND report_month=month_start
       AND operating_profit=88 AND operating_profit_per_hour=8.80 AND profit_margin=44 AND financial_status='PROFIT')
    THEN RAISE EXCEPTION 'Expected 88 profit, 8.80/hour, 44 percent margin'; END IF;
    passed := passed+1;

    stage := 'Income-only month and missing hours';
    IF NOT EXISTS (SELECT FROM vw_monthly_dashboard WHERE user_id=u AND report_month=DATE '2026-04-01'
       AND operating_profit=50 AND expense_entries=0 AND operating_profit_per_hour IS NULL)
    THEN RAISE EXCEPTION 'Expected 50 profit and NULL hourly rate'; END IF;
    passed := passed+1;

    stage := 'Expense-only month and user isolation';
    INSERT INTO expenses(user_id,category_id,expense_date,total_amount)
    VALUES(other_user,efka,month_start,260) RETURNING id INTO other_item;
    IF NOT EXISTS (SELECT FROM vw_monthly_dashboard WHERE user_id=other_user AND report_month=month_start
       AND operating_profit=-260 AND income_entries=0 AND financial_status='LOSS')
    THEN RAISE EXCEPTION 'Expected isolated loss of 260'; END IF;
    passed := passed+1;

    stage := 'Tax profile and reminder owner';
    INSERT INTO tax_profiles(user_id,tax_year,business_start_date,vat_status,vat_rate)
    VALUES(u,2026,month_start,'STANDARD',24) RETURNING id INTO profile;
    INSERT INTO tax_obligations(tax_profile_id,obligation_type,period_start,period_end,estimated_amount,confirmed_amount,due_date)
    VALUES(profile,'VAT',month_start,month_start+30,650,600,CURRENT_DATE+10) RETURNING id INTO debt;
    rejected := false;
    BEGIN
      INSERT INTO notifications(user_id,tax_obligation_id,notification_type,title,message,scheduled_at)
      VALUES(other_user,debt,'VAT_REMINDER','Test','Wrong owner',NOW()+interval '1 day');
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'Tax obligation does not belong to the notification recipient' THEN RAISE; END IF;
      rejected := true;
    END;
    IF NOT rejected THEN RAISE EXCEPTION 'Wrong notification owner accepted'; END IF;
    passed := passed+1;

    stage := 'Partial payment';
    INSERT INTO notifications(user_id,tax_obligation_id,notification_type,title,message,scheduled_at)
    VALUES(u,debt,'VAT_REMINDER','Test','Pending',NOW()+interval '1 day') RETURNING id INTO reminder;
    INSERT INTO tax_payments(tax_obligation_id,amount,payment_date) VALUES(debt,200,CURRENT_DATE);
    IF NOT EXISTS (SELECT FROM vw_tax_obligation_summary WHERE obligation_id=debt
       AND remaining_amount=400 AND payment_status='PARTIALLY_PAID' AND amount_status='CONFIRMED')
       OR NOT EXISTS (SELECT FROM notifications WHERE id=reminder AND cancelled_at IS NULL)
    THEN RAISE EXCEPTION 'Expected 400 outstanding and active reminder'; END IF;
    passed := passed+1;

    stage := 'Full payment and reminder cancellation';
    INSERT INTO tax_payments(tax_obligation_id,amount,payment_date) VALUES(debt,400,CURRENT_DATE);
    IF NOT EXISTS (SELECT FROM vw_tax_obligation_summary WHERE obligation_id=debt
       AND payment_count=2 AND total_paid=600 AND remaining_amount=0 AND payment_status='PAID')
       OR NOT EXISTS (SELECT FROM notifications WHERE id=reminder AND cancelled_at IS NOT NULL)
    THEN RAISE EXCEPTION 'Expected paid balance and cancelled reminder'; END IF;
    passed := passed+1;

    stage := 'Payment ownership';
    INSERT INTO tax_obligations(tax_profile_id,obligation_type,period_start,period_end,estimated_amount)
    VALUES(profile,'EFKA',month_start,month_start+30,260) RETURNING id INTO insurance;
    rejected := false;
    BEGIN
      INSERT INTO tax_payments(tax_obligation_id,expense_id,amount,payment_date)
      VALUES(insurance,other_item,260,month_start);
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'Tax obligation and expense must belong to the same user' THEN RAISE; END IF;
      rejected := true;
    END;
    IF NOT rejected THEN RAISE EXCEPTION 'Wrong expense owner accepted'; END IF;
    passed := passed+1;

    stage := 'EFKA amount';
    INSERT INTO expenses(user_id,category_id,expense_date,total_amount)
    VALUES(u,efka,month_start,260) RETURNING id INTO item;
    rejected := false;
    BEGIN
      INSERT INTO tax_payments(tax_obligation_id,expense_id,amount,payment_date)
      VALUES(insurance,item,259,month_start);
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'Payment amount must match the expense amount' THEN RAISE; END IF;
      rejected := true;
    END;
    IF NOT rejected THEN RAISE EXCEPTION 'Wrong EFKA amount accepted'; END IF;
    passed := passed+1;

    stage := 'EFKA counted once';
    INSERT INTO tax_payments(tax_obligation_id,expense_id,amount,payment_date)
    VALUES(insurance,item,260,month_start);
    IF NOT EXISTS (SELECT FROM vw_monthly_dashboard WHERE user_id=u AND report_month=month_start
       AND efka_expenses=260 AND operating_profit=-172)
    THEN RAISE EXCEPTION 'EFKA amount counted incorrectly'; END IF;
    passed := passed+1;

    -- Roll back this block only. Local variables keep their values.
    RAISE SQLSTATE 'Z9001' USING MESSAGE = 'Discard fixtures';
  EXCEPTION
    WHEN SQLSTATE 'Z9001' THEN NULL;
    WHEN OTHERS THEN
      RAISE EXCEPTION 'FAIL [%] after % passes: % (SQLSTATE %)', stage, passed, SQLERRM, SQLSTATE;
  END;
  IF passed <> 19 OR EXISTS (SELECT FROM users WHERE id IN (u,other_user)) THEN
     RAISE EXCEPTION 'Incomplete tests or cleanup failed';
  END IF;
  RAISE NOTICE 'PASS: 19/19 checks. Test rows rolled back.';
END;
$tests$;

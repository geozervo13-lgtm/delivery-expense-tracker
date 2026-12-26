# Database Design

## 1. Database Overview

- Database Management System: PostgreSQL
- Database Name: delivery_expense_tracker
- Database Model: Relational
- Naming Convention: snake_case
- Primary Key Strategy: BIGINT IDENTITY
- Currency: EUR

## 2. Database Tables

### 2.1 Users

Table name: `users`

Stores user account information and authentication data.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| first_name | VARCHAR(50) | NOT NULL |
| last_name | VARCHAR(50) | NOT NULL |
| email | VARCHAR(254) | NOT NULL, UNIQUE |
| password_hash | VARCHAR(255) | NOT NULL |
| phone_number | VARCHAR(20) | NOT NULL |
| afm | VARCHAR(9) | OPTIONAL, CHECK (9 digits) |
| birth_date | DATE | OPTIONAL |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
### 2.2 User Settings

Table name: `user_settings`

Stores individual user preferences and application settings.

| Column | Data Type | Constraints |
|---|---|---|
| user_id | BIGINT | PRIMARY KEY, FOREIGN KEY |
| language | VARCHAR(2) | NOT NULL, DEFAULT 'el' |
| theme | VARCHAR(10) | NOT NULL, DEFAULT 'light' |
| tax_notifications | BOOLEAN | NOT NULL, DEFAULT TRUE |
| efka_notifications | BOOLEAN | NOT NULL, DEFAULT TRUE |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- user_id references users(id).
- Relationship type: One-to-One (1:1).
- ON DELETE CASCADE.

#### Additional Constraints

- Language must be either 'el' or 'en'.
- Theme must be either 'light' or 'dark'.
- Each user can have only one settings record.
- Default settings are created during user registration.
### 2.3 Platforms

Table name: `platforms`

Stores the available delivery platforms supported by
the application.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| name | VARCHAR(100) | NOT NULL, UNIQUE |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- One platform can have multiple income entries.
- Relationship type: One-to-Many (1:N).
- Referenced by income_entries(platform_id).

#### Additional Constraints

- Platform names must be unique.
- Platform names must not be empty.
- Inactive platforms cannot be selected for new income entries.
- Historical income entries must remain accessible.
- Platforms with existing income entries cannot be deleted.

#### Initial Data

- efood
- Wolt
- BOX
### 2.4 Income Entries

Table name: `income_entries`

Stores income records associated with users and delivery
platforms.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| user_id | BIGINT | FOREIGN KEY, NOT NULL |
| platform_id | BIGINT | FOREIGN KEY, NOT NULL |
| start_date | DATE | NOT NULL |
| end_date | DATE | NOT NULL |
| platform_earnings | NUMERIC(12,2) | NOT NULL |
| electronic_tips | NUMERIC(12,2) | NOT NULL, DEFAULT 0 |
| cash_tips | NUMERIC(12,2) | NOT NULL, DEFAULT 0 |
| working_hours | NUMERIC(6,2) | OPTIONAL |
| notes | TEXT | OPTIONAL |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- user_id references users(id).
- platform_id references platforms(id).
- One user can have multiple income entries.
- One platform can have multiple income entries.
- Both relationships are One-to-Many (1:N).

#### Database Constraints

- CHECK (end_date >= start_date)
- CHECK (platform_earnings >= 0)
- CHECK (electronic_tips >= 0)
- CHECK (electronic_tips <= platform_earnings)
- CHECK (cash_tips >= 0)
- CHECK (working_hours > 0)

#### Business Rules

- Platform earnings include electronic tips and bonuses.
- Platform earnings exclude VAT added during invoicing.
- Cash tips are recorded separately.
- Working hours are optional and stored as decimal hours.
- Income entries can be edited within 24 hours of creation.
- Overlapping income periods for the same user and platform
  must trigger a warning.
- Daily entries use identical start and end dates.

#### Derived Values

The following values are calculated dynamically:

- Base earnings = platform earnings - electronic tips
- Total tips = electronic tips + cash tips
- Total earnings = platform earnings + cash tips
- Gross hourly earnings = total earnings / working hours

Hourly earnings are calculated only when sufficient
working-hour data is available.
### 2.5 Expense Categories

Table name: `expense_categories`

Stores predefined expense categories with multilingual
support.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| code | VARCHAR(50) | NOT NULL, UNIQUE |
| name_el | VARCHAR(100) | NOT NULL |
| name_en | VARCHAR(100) | NOT NULL |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- One expense category can have multiple expenses.
- Relationship type: One-to-Many (1:N).
- Referenced by expenses(category_id).

#### Additional Constraints

- Category codes must be unique.
- Category names must not be empty.
- Inactive categories cannot be selected for new expenses.
- Categories with existing expenses cannot be deleted.

#### Initial Data

| Code | Greek | English |
|---|---|---|
| FUEL | Καύσιμα | Fuel |
| MAINTENANCE | Συντήρηση | Maintenance |
| SPARE_PARTS | Ανταλλακτικά | Spare Parts |
| TIRES | Ελαστικά | Tires |
| INSURANCE | Ασφάλεια | Insurance |
| EQUIPMENT | Εξοπλισμός | Equipment |
| TELECOMMUNICATIONS | Τηλεπικοινωνίες | Telecommunications |
| ACCOUNTANT | Λογιστής | Accountant |
| EFKA | ΕΦΚΑ | Social Insurance |
| OTHER | Λοιπά | Other |

### 2.6 Expenses

Table name: `expenses`

Stores business expenses recorded by users.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| user_id | BIGINT | FOREIGN KEY, NOT NULL |
| category_id | BIGINT | FOREIGN KEY, NOT NULL |
| expense_date | DATE | NOT NULL |
| total_amount | NUMERIC(12,2) | NOT NULL |
| vat_amount | NUMERIC(12,2) | NOT NULL, DEFAULT 0 |
| deductible_vat | NUMERIC(12,2) | NOT NULL, DEFAULT 0 |
| description | TEXT | OPTIONAL |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- user_id references users(id).
- category_id references expense_categories(id).
- One user can have multiple expenses.
- One category can have multiple expenses.
- Both relationships are One-to-Many (1:N).

#### Database Constraints

- CHECK (total_amount > 0)
- CHECK (vat_amount >= 0)
- CHECK (vat_amount <= total_amount)
- CHECK (deductible_vat >= 0)
- CHECK (deductible_vat <= vat_amount)

#### Business Rules

- Expenses are recorded independently of income entries.
- Expenses are assigned to their transaction dates.
- Expenses can be recorded retrospectively.
- EFKA contributions are recorded when paid.
- EFKA contributions must not be deducted twice.
- Expenses may be associated with an invoice.
- Deductible VAT is determined by applicable tax rules.

#### Derived Values

- Net invoice amount = total_amount - vat_amount
- Effective expense amount = total_amount - deductible_vat
### 2.7 Invoices

Table name: `invoices`

Stores invoice metadata, file references and OCR
processing results.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| user_id | BIGINT | FOREIGN KEY, NOT NULL |
| expense_id | BIGINT | FOREIGN KEY, UNIQUE, OPTIONAL |
| invoice_number | VARCHAR(100) | OPTIONAL |
| supplier_name | VARCHAR(150) | OPTIONAL |
| supplier_afm | VARCHAR(9) | OPTIONAL |
| issue_date | DATE | OPTIONAL |
| file_name | VARCHAR(255) | NOT NULL |
| storage_key | VARCHAR(500) | UNIQUE, NOT NULL |
| file_type | VARCHAR(50) | NOT NULL |
| file_size | BIGINT | NOT NULL |
| ocr_status | VARCHAR(20) | NOT NULL, DEFAULT 'PENDING' |
| ocr_data | JSONB | OPTIONAL |
| uploaded_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| confirmed_at | TIMESTAMPTZ | OPTIONAL |

#### Relationships

- user_id references users(id).
- expense_id references expenses(id).
- One user can upload multiple invoices.
- Each invoice can be linked to one expense.
- Each expense can have at most one invoice.
- Linked invoices and expenses must belong to the same user.

#### Database Constraints

- CHECK (file_size > 0)
- CHECK (supplier_afm ~ '^[0-9]{9}$')
- Allowed OCR statuses:
  - PENDING
  - PROCESSING
  - COMPLETED
  - FAILED
- Allowed file types:
  - image/jpeg
  - image/png
  - application/pdf

#### Business Rules

- Invoice files shall be stored in private file storage.
- The database shall store file references and metadata.
- OCR results shall be stored in JSONB format.
- Users must confirm extracted data before recording expenses.
- Failed OCR processing shall allow manual data entry.
- Confirmed invoices must have an issue date.
- Invoice expenses shall use the invoice issue date.
- Upload dates shall be stored separately.
- Confirmed invoices must not create duplicate expenses.
- Potential duplicate invoices shall trigger a warning.
- Financial calculations shall use confirmed expense records.

#### Duplicate Detection

Potential duplicate invoices shall be identified using:

- User ID
- Supplier Tax Identification Number
- Invoice number
- Invoice issue date

#### Security Requirements

- Uploaded files must be validated before storage.
- Files must be accessible only to authorized users.
- Storage keys must be generated by the application.
- Original file names must not determine storage paths.
- Invoice files must not be stored in the Git repository.
- File storage must be included in the backup strategy.
### 2.8 Tax Profiles

Table name: `tax_profiles`

Stores annual tax configuration and relevant financial
information for each user.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| user_id | BIGINT | FOREIGN KEY, NOT NULL |
| tax_year | SMALLINT | NOT NULL |
| business_start_date | DATE | NOT NULL |
| vat_status | VARCHAR(20) | NOT NULL |
| vat_rate | NUMERIC(5,2) | OPTIONAL |
| is_employed | BOOLEAN | NOT NULL, DEFAULT FALSE |
| employment_income | NUMERIC(12,2) | NOT NULL, DEFAULT 0 |
| dependent_children | SMALLINT | NOT NULL, DEFAULT 0 |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- user_id references users(id).
- One user can have multiple annual tax profiles.
- Relationship type: One-to-Many (1:N).

#### Database Constraints

- UNIQUE (user_id, tax_year)
- CHECK (tax_year > 0)
- CHECK (vat_rate BETWEEN 0 AND 100)
- CHECK (employment_income >= 0)
- CHECK (dependent_children >= 0)
- CHECK (vat_status IN ('STANDARD', 'EXEMPT'))

#### Business Rules

- Each user can have one tax profile per fiscal year.
- Historical tax profiles must remain accessible.
- VAT calculations must respect the applicable VAT status.
- Tax calculations must consider additional employment income.
- Tax calculations must consider applicable tax reductions.
- Tax rules must be configurable by fiscal year.
- Tax calculations must be identified as estimates.
- Tax rules must be verified before implementation.

### 2.9 Tax Obligations

Table name: `tax_obligations`

Stores estimated and confirmed financial obligations,
payment progress and payment deadlines.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| tax_profile_id | BIGINT | FOREIGN KEY, NOT NULL |
| obligation_type | VARCHAR(30) | NOT NULL |
| period_start | DATE | NOT NULL |
| period_end | DATE | NOT NULL |
| estimated_amount | NUMERIC(12,2) | NOT NULL, DEFAULT 0 |
| confirmed_amount | NUMERIC(12,2) | OPTIONAL |
| due_date | DATE | OPTIONAL |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- tax_profile_id references tax_profiles(id).
- One tax profile can have multiple tax obligations.
- Relationship type: One-to-Many (1:N).

#### Database Constraints

- CHECK (period_end >= period_start)
- CHECK (estimated_amount >= 0)
- CHECK (confirmed_amount >= 0)


#### Supported Obligation Types

- VAT
- INCOME_TAX
- ADVANCE_TAX
- EFKA

#### Business Rules

- Confirmed amounts take priority over estimated amounts.
- Users can record partial or full payments.
- Paid obligations must be excluded from outstanding reserves.
- Payment deadlines may be used for notifications.
- Outstanding balances must be recalculated after payments.
- EFKA payments must not create duplicate expenses.
- VAT credits must be tracked separately from payable amounts.
- Monthly estimates must not duplicate official obligations.
- Historical obligations must remain accessible.

#### Derived Values

- Applicable amount = COALESCE(confirmed_amount, estimated_amount)
- Total paid = COALESCE(SUM(tax_payments.amount), 0)
- Outstanding balance = GREATEST(0, applicable amount - total paid)
- Tax reserve = sum of outstanding balances

#### Derived Payment Status

- UNPAID
- PARTIALLY_PAID
- PAID
- OVERDUE
### 2.10 Notifications

Table name: `notifications`

Stores user notifications, scheduled reminders and
notification delivery information.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| user_id | BIGINT | FOREIGN KEY, NOT NULL |
| tax_obligation_id | BIGINT | FOREIGN KEY, OPTIONAL |
| invoice_id | BIGINT | FOREIGN KEY, OPTIONAL |
| notification_type | VARCHAR(50) | NOT NULL |
| title | VARCHAR(150) | NOT NULL |
| message | TEXT | NOT NULL |
| scheduled_at | TIMESTAMPTZ | NOT NULL |
| sent_at | TIMESTAMPTZ | OPTIONAL |
| read_at | TIMESTAMPTZ | OPTIONAL |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- user_id references users(id).
- tax_obligation_id references tax_obligations(id).
- invoice_id references invoices(id).
- One user can receive multiple notifications.
- One tax obligation can trigger multiple notifications.
- One invoice can trigger multiple notifications.
- Referenced records must belong to the notification recipient.

#### Supported Notification Types

- VAT_REMINDER
- EFKA_REMINDER
- INCOME_TAX_REMINDER
- ADVANCE_TAX_REMINDER
- OVERDUE_PAYMENT
- INVOICE_PROCESSED
- INVOICE_FAILED
- SYSTEM

#### Database Constraints

- Notification titles must not be empty.
- Notification messages must not be empty.
- Notification types must belong to the supported list.
- Read notifications must have a read timestamp.
- Unread notifications must have a NULL read timestamp.
- A notification cannot reference both an invoice
  and a tax obligation.

#### Business Rules

- Notifications must respect user preferences.
- Notifications must support Greek and English.
- Payment reminders must only concern outstanding obligations.
- Paid obligations must not trigger new payment reminders.
- Pending reminders must be cancelled when obligations are settled.
- Duplicate reminders must be prevented.
- Users can mark notifications as read.
- Users can access their notification history.
- Notification processing must run automatically.
- Notifications must not expose sensitive financial information
  to unauthorized users.
### 2.11 Tax Payments

Table name: `tax_payments`

Stores individual payments associated with financial
obligations and preserves payment history.

| Column | Data Type | Constraints |
|---|---|---|
| id | BIGINT | PRIMARY KEY, IDENTITY |
| tax_obligation_id | BIGINT | FOREIGN KEY, NOT NULL |
| expense_id | BIGINT | FOREIGN KEY, UNIQUE, OPTIONAL |
| amount | NUMERIC(12,2) | NOT NULL |
| payment_date | DATE | NOT NULL |
| notes | TEXT | OPTIONAL |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() |

#### Relationships

- tax_obligation_id references tax_obligations(id).
- expense_id references expenses(id).
- One obligation can have multiple payments.
- A payment may be linked to an expense.
- Linked records must belong to the same user.

#### Database Constraints

- CHECK (amount > 0)

#### Business Rules

- Partial payments are supported.
- Payment history must be preserved.
- Total paid amounts are calculated from payment records.
- EFKA payments must reference their corresponding expense.
- Linked EFKA payments and expenses must have matching amounts.
- Payments must not create duplicate financial deductions.
## 3. Entity Relationship Diagram (ERD)

The following diagram illustrates the relationships
between the application's database tables.

```mermaid
erDiagram
    USERS ||--|| USER_SETTINGS : has
    USERS ||--o{ INCOME_ENTRIES : records
    USERS ||--o{ EXPENSES : records
    USERS ||--o{ INVOICES : uploads
    USERS ||--o{ TAX_PROFILES : maintains
    USERS ||--o{ NOTIFICATIONS : receives

    PLATFORMS ||--o{ INCOME_ENTRIES : generates

    EXPENSE_CATEGORIES ||--o{ EXPENSES : categorizes
    EXPENSES o|--o| INVOICES : documents

    TAX_PROFILES ||--o{ TAX_OBLIGATIONS : includes
    TAX_OBLIGATIONS ||--o{ TAX_PAYMENTS : receives

    TAX_OBLIGATIONS o|--o{ NOTIFICATIONS : triggers
    INVOICES o|--o{ NOTIFICATIONS : triggers

    EXPENSES o|--o| TAX_PAYMENTS : linked
```

## 4. Database Relationship Summary

| Parent Table | Related Table | Relationship |
|---|---|---|
| users | user_settings | 1:1 |
| users | income_entries | 1:N |
| users | expenses | 1:N |
| users | invoices | 1:N |
| users | tax_profiles | 1:N |
| users | notifications | 1:N |
| platforms | income_entries | 1:N |
| expense_categories | expenses | 1:N |
| expenses | invoices | Optional 1:1 |
| tax_profiles | tax_obligations | 1:N |
| tax_obligations | tax_payments | 1:N |
| tax_obligations | notifications | Optional 1:N |
| invoices | notifications | Optional 1:N |
| expenses | tax_payments | Optional 1:1 |

## 5. Database Design Principles

- Relational database architecture.
- Normalization targeting Third Normal Form (3NF).
- Primary keys for entity identification.
- Foreign keys for referential integrity.
- CHECK constraints for data validation.
- UNIQUE constraints for duplicate prevention.
- Decimal arithmetic for monetary values.
- Dynamic calculation of derived financial values.
- Historical financial data preservation.
- Separation of file storage and database records.
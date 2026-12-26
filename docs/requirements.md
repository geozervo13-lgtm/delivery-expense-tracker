# Delivery Expense Tracker

## 1. Introduction

### 1.1 Purpose

Delivery Expense Tracker is a full-stack web application
designed to help freelance delivery drivers manage their
income, expenses and financial obligations.

The application aims to provide users with a clear
overview of their financial performance through automated
calculations, financial reports and statistics.

### 1.2 Target Audience

The application is intended for freelance delivery drivers
working with delivery platforms such as:

- efood
- Wolt
- Other delivery service providers

## 2. Project Scope

The application will provide the following core features:

- User registration and authentication
- Income and expense management
- Invoice scanning and storage using OCR
- VAT calculation and estimation
- Income tax estimation
- Social insurance contribution tracking
- Financial performance analysis
- Delivery platform comparison
- Financial reports and data export
- Tax payment reminders
- Multilingual support (Greek and English)
- Responsive design for desktop and mobile devices
## 3. Functional Requirements

### 3.1 User Management

- FR-001: Users shall register using an email address and password.
- FR-002: Users shall log in and log out of their accounts.
- FR-003: Users shall reset forgotten passwords.
- FR-004: Users shall update their personal information.
- FR-005: Users shall provide a phone number during registration.
- FR-006: Users shall optionally provide their Tax Identification Number (AFM).
- FR-007: Users shall select their preferred language.
- FR-008: Users shall delete their accounts.
- FR-009: Users shall optionally enable two-factor authentication (2FA).

### 3.2 Income Management

- FR-010: Users shall record their delivery income.
- FR-011: Users shall select the delivery platform.
- FR-012: Users shall record electronic tips included in platform earnings.
- FR-013: Users shall optionally record cash tips.
- FR-014: Users shall optionally record working hours.
- FR-015: Users shall record daily, weekly, half-monthly or monthly income.
- FR-016: Users shall edit income entries within 24 hours of creation.
- FR-017: The system shall prevent duplicate counting of electronic tips.
- FR-018: The system shall warn users about overlapping income periods.

### 3.3 Expense Management

- FR-019: Users shall record business expenses.
- FR-020: Users shall select an expense category.
- FR-021: Users shall specify the expense date and amount.
- FR-022: Users shall record VAT amounts.
- FR-023: Users shall record paid social insurance contributions (EFKA).
- FR-024: Users shall edit and delete expense entries.
- FR-025: Users shall optionally add expense descriptions.

### 3.4 Invoice Management

- FR-026: Users shall upload invoices in JPG, PNG or PDF format.
- FR-027: Users shall capture invoices using their device camera.
- FR-028: The system shall extract invoice data using OCR.
- FR-029: Users shall review and correct extracted invoice data.
- FR-030: The system shall detect potential duplicate invoices.
- FR-031: The system shall categorize expenses by invoice issue date.
- FR-032: Users shall access their stored invoices.

### 3.5 Tax Management

- FR-033: Users shall configure their tax profiles.
- FR-034: Users shall specify their VAT status.
- FR-035: Users shall specify their business start date.
- FR-036: Users shall declare additional employment income.
- FR-037: The system shall estimate payable VAT.
- FR-038: The system shall calculate eligible deductible VAT.
- FR-039: The system shall estimate income tax.
- FR-040: The system shall estimate advance income tax payments.
- FR-041: The system shall calculate recommended tax reserves.
- FR-042: Users shall mark tax obligations as paid.

### 3.6 Dashboard and Statistics

- FR-043: The system shall display total revenue.
- FR-044: The system shall display total expenses.
- FR-045: The system shall display estimated net profit.
- FR-046: The system shall display total tips.
- FR-047: The system shall calculate gross and net hourly earnings.
- FR-048: The system shall compare delivery platform performance.
- FR-049: Users shall filter financial data by date range.
- FR-050: The system shall display financial charts.
- FR-051: The system shall automatically update financial statistics.
- FR-052: Users shall access previous financial years.

### 3.7 Reports and Notifications

- FR-053: Users shall export financial reports in PDF format.
- FR-054: Users shall export financial reports in Excel format.
- FR-055: Users shall receive configurable tax payment reminders.
- FR-056: Users shall receive configurable EFKA payment reminders.

### 3.8 Application Settings

- FR-057: Users shall switch between light and dark mode.
- FR-058: Users shall switch between Greek and English.
- FR-059: Users shall manage notification preferences.
- FR-060: Users shall update their tax profile settings.
## 4. Non-Functional Requirements

### 4.1 Security

- NFR-001: User passwords shall be stored using secure password hashing.
- NFR-002: All production communication shall use HTTPS.
- NFR-003: Users shall only access their own financial data.
- NFR-004: The system shall validate all user inputs.
- NFR-005: The system shall protect against SQL injection.
- NFR-006: The system shall protect against Cross-Site Scripting (XSS).
- NFR-007: The system shall protect against Cross-Site Request Forgery (CSRF).
- NFR-008: Authentication attempts shall be rate-limited.
- NFR-009: Sensitive credentials shall not be stored in source code.
- NFR-010: Uploaded files shall be validated before storage.
- NFR-011: Sensitive personal and financial data shall be encrypted at rest.
- NFR-012: User sessions shall expire after a defined period of inactivity.

### 4.2 Performance

- NFR-013: The dashboard shall load within two seconds under normal operating conditions.
- NFR-014: Standard API requests shall complete within 500 milliseconds under normal load.
- NFR-015: Invoice processing shall not block other application operations.

### 4.3 Usability

- NFR-016: The application shall provide a responsive user interface.
- NFR-017: The application shall support desktop, tablet and mobile devices.
- NFR-018: The application shall provide clear error messages.
- NFR-019: The application shall provide consistent navigation.
- NFR-020: The application shall target WCAG 2.2 Level AA accessibility.

### 4.4 Reliability

- NFR-021: The system shall maintain financial data consistency.
- NFR-022: The system shall perform automated daily database backups.
- NFR-023: Backups shall be tested periodically for successful restoration.
- NFR-024: The system shall prevent duplicate financial transactions.
- NFR-025: Failed transactions shall not leave partially saved financial records.

### 4.5 Maintainability

- NFR-026: The application shall follow a layered architecture.
- NFR-027: Source code shall follow consistent naming conventions.
- NFR-028: Business logic shall be covered by automated unit tests.
- NFR-029: API endpoints shall be documented.
- NFR-030: Application configuration shall be separated from source code.

### 4.6 Scalability

- NFR-031: The system shall support multiple concurrent users.
- NFR-032: Financial records shall support efficient retrieval through appropriate database indexes.
- NFR-033: The application shall support future feature expansion.

### 4.7 Privacy and Data Protection

- NFR-034: Personal data processing shall comply with applicable GDPR requirements.
- NFR-035: The system shall collect only necessary personal information.
- NFR-036: Users shall be able to request the deletion of their personal data.
- NFR-037: Sensitive information shall not be exposed in application logs.

### 4.8 Financial Accuracy

- NFR-038: Monetary calculations shall use decimal arithmetic.
- NFR-039: Financial rounding rules shall be consistent and documented.
- NFR-040: Tax calculation rules shall be configurable by fiscal year.
- NFR-041: Estimated tax obligations shall be clearly identified as estimates.
## 5. Business Rules

### 5.1 User Account Rules

- BR-001: Each user shall have a unique email address.
- BR-002: A phone number shall be mandatory during registration.
- BR-003: The Tax Identification Number (AFM) shall be optional.
- BR-004: Each user shall have an independent financial profile.
- BR-005: Users shall only manage their own financial records.

### 5.2 Income Rules

- BR-006: Platform earnings shall include bonuses and electronic tips.
- BR-007: Electronic tips shall not be counted twice.
- BR-008: Cash tips shall be recorded separately.
- BR-009: Platform earnings shall be entered before VAT is added.
- BR-010: Electronic tips shall not exceed total platform earnings.
- BR-011: Income amounts shall not be negative.
- BR-012: Working hours shall be optional.
- BR-013: Recorded working hours shall be greater than zero.
- BR-014: Each income entry shall be associated with a delivery platform.
- BR-015: Income entries shall be editable within 24 hours of creation.
- BR-016: Users shall be warned about overlapping income periods.

### 5.3 Expense Rules

- BR-017: Each expense shall belong to an expense category.
- BR-018: Expense amounts shall be greater than zero.
- BR-019: Expenses shall be associated with their transaction dates.
- BR-020: Expenses shall be independent of income entries.
- BR-021: Expenses shall not require daily registration.
- BR-022: EFKA contributions shall be recorded when paid.
- BR-023: EFKA contributions shall not be deducted automatically.
- BR-024: Recorded VAT shall not exceed the total expense amount.
- BR-025: Deductible VAT shall not exceed recorded VAT.

### 5.4 Invoice Rules

- BR-026: Invoices shall be assigned to their issue dates.
- BR-027: Invoice upload dates shall be stored separately.
- BR-028: Extracted invoice data shall require user confirmation.
- BR-029: Potential duplicate invoices shall trigger a warning.
- BR-030: Confirmed invoices shall update the associated expense records.
- BR-031: Invoice records shall not create duplicate expenses.

### 5.5 VAT Rules

- BR-032: VAT calculations shall respect the user's VAT status.
- BR-033: VAT rates shall be configurable by fiscal year.
- BR-034: Only eligible deductible VAT shall reduce estimated VAT obligations.
- BR-035: VAT calculations shall distinguish input VAT from output VAT.
- BR-036: VAT estimates shall update after relevant financial changes.
- BR-037: Negative VAT balances shall be displayed separately as estimated VAT credits.
- BR-038: Monthly VAT estimates shall be distinguished from official reporting periods.

### 5.6 Income Tax Rules

- BR-039: Income tax calculations shall use the applicable fiscal year's rules.
- BR-040: Tax calculations shall consider declared employment income.
- BR-041: Tax calculations shall consider the business start date.
- BR-042: Applicable tax reductions shall be considered.
- BR-043: Advance income tax payments shall be estimated separately.
- BR-044: Tax calculations shall consider age and dependent children where applicable.
- BR-045: Tax estimates shall be recalculated when relevant data changes.
- BR-046: Paid tax obligations shall not be included in outstanding tax reserves.

### 5.7 Financial Calculation Rules

- BR-047: Total tips shall include electronic and cash tips.
- BR-048: Total earnings shall include platform earnings and cash tips.
- BR-049: VAT shall be excluded from operating revenue.
- BR-050: Recoverable VAT shall be excluded from operating expenses.
- BR-051: Paid EFKA contributions shall be deducted only once.
- BR-052: Estimated net profit shall account for applicable expenses and tax provisions.
- BR-053: Hourly earnings shall only be calculated when sufficient working-hour data is available.
- BR-054: Financial calculations shall use EUR as the default currency.

### 5.8 Statistics and Reporting Rules

- BR-055: Financial statistics shall update after every relevant data modification.
- BR-056: Platform comparisons shall use equivalent financial metrics.
- BR-057: Users shall filter statistics by selected date ranges.
- BR-058: Historical financial records shall remain accessible.
- BR-059: Financial reports shall distinguish actual payments from estimated obligations.
- BR-060: Financial reports shall reflect the selected reporting period.
## 6. Future Features

The following features are planned for future releases
and are outside the initial application scope.

### 6.1 Vehicle Management

- Vehicle registration and management
- Vehicle mileage tracking
- Fuel consumption monitoring
- Maintenance history
- Oil change reminders
- Insurance expiration reminders
- Cost per kilometer calculation

### 6.2 Financial Goals

- Monthly income targets
- Annual income targets
- Savings goals
- Financial goal progress tracking
- Required daily earnings calculation

### 6.3 Advanced Analytics

- Income forecasting
- Expense forecasting
- Historical performance comparisons
- Most profitable working days
- Personalized financial insights

### 6.4 Mobile Application

- Progressive Web Application (PWA)
- Native Android application
- Native iOS application
- Offline data entry
- Automatic data synchronization

### 6.5 External Integrations

- Accounting software integration
- Delivery platform integration through authorized APIs
- Calendar integration
- Cloud backup integration
-- ==========================================
-- Seed Data: Delivery Platforms
-- ==========================================

INSERT INTO platforms (name)
VALUES
    ('efood'),
    ('Wolt'),
    ('BOX')
ON CONFLICT DO NOTHING;

-- ==========================================
-- Seed Data: Expense Categories
-- ==========================================

INSERT INTO expense_categories (
    code,
    name_el,
    name_en
)
VALUES
    ('FUEL', 'Καύσιμα', 'Fuel'),
    ('MAINTENANCE', 'Συντήρηση', 'Maintenance'),
    ('SPARE_PARTS', 'Ανταλλακτικά', 'Spare Parts'),
    ('TIRES', 'Ελαστικά', 'Tires'),
    ('INSURANCE', 'Ασφάλεια', 'Insurance'),
    ('EQUIPMENT', 'Εξοπλισμός', 'Equipment'),
    ('TELECOMMUNICATIONS', 'Τηλεπικοινωνίες', 'Telecommunications'),
    ('ACCOUNTANT', 'Λογιστής', 'Accountant'),
    ('EFKA', 'ΕΦΚΑ', 'Social Insurance'),
    ('OTHER', 'Λοιπά', 'Other')
ON CONFLICT DO NOTHING;


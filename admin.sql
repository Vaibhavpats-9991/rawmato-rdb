CREATE TABLE IF NOT EXISTS rm_billing_details (
    business_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_name VARCHAR(255) NOT NULL,
    headquarters_address TEXT, -- Company HQ address
    country_code CHAR(2) NOT NULL, -- ISO 3166-1 alpha-2 country code (e.g., "US", "IN")
    operating_regions TEXT[],
    bank_name VARCHAR(255), -- seller's bank name
    bank_account_number VARCHAR(50) UNIQUE, -- Bank account number
    tax_id VARCHAR(50) UNIQUE, -- Global Tax ID (e.g., GST, VAT, EIN, etc.)
    registration_number VARCHAR(100) UNIQUE, -- Government registration number
    currency VARCHAR(3) DEFAULT 'USD', -- Currency (ISO 4217)
    tax_rate DECIMAL(5,2) DEFAULT 0.00,
    accepted_payment_methods TEXT[] CHECK (payment_method IN ('credit_card', 'paypal', 'bank_transfer', 'upi')) NOT NULL,
);
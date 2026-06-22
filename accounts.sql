-- DROP TABLE buyers;
-- DROP TABLE sellers;
-- DROP TABLE users;

CREATE TABLE IF NOT EXISTS users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- Scalable unique ID
    email VARCHAR(255) UNIQUE, -- Email-based login
    phone VARCHAR(20) UNIQUE, -- Phone-based login
    password_hash TEXT, -- Hashed password for security
    google_auth BOOLEAN DEFAULT FALSE, -- Google SSO enabled?
    
    -- Personal Info
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    full_name VARCHAR(255) GENERATED ALWAYS AS (first_name || ' ' || last_name) STORED, -- Auto-generated full name
    profile_picture TEXT, -- Link to profile picture

    -- Role & Permissions
    role TEXT CHECK (role IN ('buyer', 'seller', 'admin', 'logistics', 'support')) DEFAULT 'buyer',
    permission_level INT DEFAULT 1, -- Supports RBAC (Role-Based Access Control)

    -- Global Readiness
    country_code CHAR(2), -- ISO country code (e.g., "US", "IN")
    preferred_language VARCHAR(10) DEFAULT 'en', -- Preferred UI language
    timezone VARCHAR(50) DEFAULT 'UTC', -- User timezone for localization
    currency VARCHAR(3) DEFAULT 'USD', -- Preferred currency (ISO 4217 format)

    -- Authentication & Security
    email_verified BOOLEAN DEFAULT FALSE, -- Email verification flag
    phone_verified BOOLEAN DEFAULT FALSE, -- Phone verification flag
    last_login TIMESTAMP, -- Tracks last user login
    failed_login_attempts INT DEFAULT 0, -- To prevent brute-force attacks
    mfa_enabled BOOLEAN DEFAULT FALSE, -- Multi-factor authentication flag
    password_reset_token TEXT, -- Token for password reset
    password_reset_expiry TIMESTAMP, -- Expiry time for reset token

    -- GDPR & Compliance
    terms_accepted BOOLEAN DEFAULT FALSE, -- User accepted Terms & Conditions?
    marketing_opt_in BOOLEAN DEFAULT FALSE, -- User subscribed to marketing emails?
    data_consent_given BOOLEAN DEFAULT FALSE, -- User allowed data processing?
    
    -- Meta Information
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);


CREATE TABLE IF NOT EXISTS sellers (
    seller_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- Unique identifier for scalability
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE, -- Link to users table
    stripe_customer_id TEXT, -- Stripe customer ID for payment processing
    -- Business & Identity
    business_name VARCHAR(255) NOT NULL, -- seller's business name
    business_type VARCHAR(100) CHECK (business_type IN ('manufacturer', 'wholesaler', 'distributor', 'retailer', 'dropshipper')) NOT NULL,
    business_email VARCHAR(255) UNIQUE,
    tax_id VARCHAR(50) UNIQUE, -- Global Tax ID (e.g., GST, VAT, EIN, etc.)
    registration_number VARCHAR(100) UNIQUE, -- Government registration number
    business_license TEXT, -- Link to uploaded business license document

    -- Contact Information
    contact_person VARCHAR(100), -- seller's representative name
    contact_email VARCHAR(255), -- Official contact email
    contact_phone VARCHAR(20), -- Official phone number
    website_url VARCHAR(255), -- Company website
    customer_support_email VARCHAR(255), -- Customer support email
    customer_support_phone VARCHAR(20), -- Support phone number

    -- Location & Logistics
    headquarters_address TEXT, -- Company HQ address
    country_code CHAR(2) NOT NULL, -- ISO 3166-1 alpha-2 country code (e.g., "US", "IN")
    operating_regions TEXT[], -- List of supported countries/regions for shipping
    warehouse_locations JSON, -- List of warehouse locations (JSON format for scalability)
    
    -- Financial & Payment Details
    bank_name VARCHAR(255), -- seller's bank name
    bank_account_number VARCHAR(50) UNIQUE, -- Bank account number
    swift_code VARCHAR(15), -- International SWIFT/BIC code
    accepted_payment_methods TEXT[], -- Accepted payment methods (e.g., PayPal, Wire Transfer, Credit Card)
    credit_limit NUMERIC(15,2), -- Credit limit assigned by the platform
    payment_terms TEXT CHECK (payment_terms IN ('NET 30', 'NET 60', 'NET 90', 'Prepaid', 'COD')) DEFAULT 'NET 30', -- Payment terms

    -- Compliance & Verification
    is_verified BOOLEAN DEFAULT FALSE, -- Whether the seller is verified
    verification_status TEXT CHECK (verification_status IN ('pending', 'approved', 'rejected')) DEFAULT 'pending',
    verification_documents JSON, -- JSON field to store uploaded compliance docs
    compliance_certifications TEXT[], -- List of certifications (e.g., ISO 9001, FDA Approved)

    -- Performance & Ratings
    avg_rating DECIMAL(3,2) DEFAULT 0.0, -- seller's average rating (0.00 to 5.00)
    total_reviews INT DEFAULT 0, -- Total number of reviews received
    total_orders_fulfilled INT DEFAULT 0, -- Orders completed successfully
    return_rate DECIMAL(6,3) DEFAULT 0.000, -- 0.000 to 100.000
    on_time_delivery_rate DECIMAL(6,3) DEFAULT 0.000,


    -- Operational Capabilities
    min_order_quantity INT DEFAULT 1, -- Minimum order quantity (MOQ)
    lead_time_days INT DEFAULT 7, -- Average lead time for fulfillment
    available_inventory JSON, -- JSON to store inventory details

    -- Platform Meta Information
    status TEXT CHECK (status IN ('active', 'inactive', 'suspended')) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS buyers (
    buyer_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- Unique identifier for scalability
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE, -- Links to users table
    stripe_customer_id TEXT, 
    -- Purchase Preferences
    preferred_payment_method TEXT CHECK (preferred_payment_method IN ('credit_card', 'debit_card', 'cod')) DEFAULT 'credit_card',
    saved_payment_methods JSON, -- Stores multiple payment methods securely (tokenized)
    preferred_language VARCHAR(10) DEFAULT 'en', -- UI language preference

    -- Shipping & Addresses
    default_shipping_address JSON, -- Primary shipping address in structured format
    saved_addresses JSON, -- List of multiple saved addresses
    country_code CHAR(2) NOT NULL, -- ISO country code for shipping localization

    -- Order & Activity Stats
    total_enquiries INT DEFAULT 0, -- Total completed orders
    total_spent_on_enquiries NUMERIC(15,2) DEFAULT 0.00, -- Total money spent on the platform
    last_enquiry_date TIMESTAMP, -- Date of the most recent order
    wishlist JSON, -- JSON list of saved favorite products

    -- Membership & Loyalty
    loyalty_points INT DEFAULT 0, -- Earned loyalty points
    membership_tier TEXT CHECK (membership_tier IN ('bronze', 'silver', 'gold', 'platinum')) DEFAULT 'bronze', -- Loyalty tier level
    referral_code VARCHAR(20) UNIQUE, -- Buyer’s referral code for incentives
    referred_by VARCHAR(20) REFERENCES buyers(referral_code) ON DELETE SET NULL, -- Who referred them?

    -- Compliance & GDPR
    data_consent_given BOOLEAN DEFAULT FALSE, -- Buyer consented to data collection?
    marketing_opt_in BOOLEAN DEFAULT FALSE, -- Opt-in for promotional offers?

    -- Platform Meta Information
    status TEXT CHECK (status IN ('active', 'inactive', 'banned')) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);


CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_sellers_user_id ON sellers(user_id);
CREATE INDEX idx_buyers_user_id ON buyers(user_id);
CREATE INDEX idx_buyers_referral_code ON buyers(referral_code);


psql -h prod-database.c7yism2sefcm.eu-west-2.rds.amazonaws.com -p 5432 -U postgres -d rawmato -W

New
psql -h rawmato-rds-instance-1.c7yism2sefcm.eu-west-2.rds.amazonaws.com -p 5432 -U rawmato -d rawmato -W

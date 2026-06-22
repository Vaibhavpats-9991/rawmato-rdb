CREATE TABLE IF NOT EXISTS seller_category_subscriptions (
    subscription_id TEXT,
    seller_id UUID REFERENCES sellers(seller_id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(category_id) ON DELETE CASCADE,
    currency VARCHAR(3) DEFAULT 'USD',
    price NUMERIC(10,2) NOT NULL,
    status TEXT CHECK (status IN ('incomplete','incomplete_expired','trialing','active','past_due','canceled','unpaid','paused', 'canceled')) DEFAULT 'incomplete', -- Status
    auto_renew BOOLEAN DEFAULT TRUE,
    plan_type TEXT CHECK (plan_type IN ('month', 'year')) DEFAULT 'month',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (subscription_id,seller_id, category_id)
);

CREATE VIEW sellers_active_category AS
SELECT
    category_id,
    seller_id,
    status
FROM seller_category_subscriptions
WHERE status = 'active';

CREATE VIEW subscription_category_view AS
SELECT
    ss.*,
    s.business_name,
    c.name
FROM seller_category_subscriptions AS ss
JOIN sellers AS s ON s.seller_id = ss.seller_id
JOIN categories AS c ON ss.category_id = c.category_id;
-- AND (end_date IS NULL OR end_date > NOW());

CREATE TABLE IF NOT EXISTS seller_payments (
    payment_id TEXT PRIMARY KEY,
    subscription_id TEXT,
    category_id UUID REFERENCES categories(category_id) ON DELETE CASCADE,
    invoice_id TEXT UNIQUE,
    seller_id UUID REFERENCES sellers(seller_id) ON DELETE CASCADE,
    amount NUMERIC(10,2) NOT NULL,
    -- discount_price NUMERIC(15,2) DEFAULT 0.00,
    currency VARCHAR(3) CHECK (currency IN ('USD', 'EUR', 'INR', 'GBP')) NOT NULL,
    -- tax_rate DECIMAL(5,2) DEFAULT 0.00,
    -- total_price_with_tax NUMERIC(15,2),
    -- total_price_with_tax NUMERIC(15,2) GENERATED ALWAYS AS 
    -- ((base_total_price - COALESCE(discount_price, 0)) * (1 + tax_rate/100)) STORED
    payment_method TEXT CHECK (payment_method IN ('credit_card', 'paypal', 'bank_transfer', 'upi')) NOT NULL,
    payment_status TEXT CHECK (payment_status IN ('pending', 'successful', 'failed', 'refunded')) DEFAULT 'pending',
    invoice_url TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    FOREIGN KEY (subscription_id,seller_id, category_id) REFERENCES seller_category_subscriptions(subscription_id,seller_id, category_id) ON DELETE CASCADE
);

-- ALTER TABLE seller_payments
-- ADD COLUMN subscription_id TEXT REFERENCES seller_category_subscriptions(subscription_id) ON DELETE CASCADE;








CREATE TABLE IF NOT EXISTS buyer_payments (
    payment_id TEXT PRIMARY KEY,
    invoice_id TEXT UNIQUE,
    buyer_id UUID REFERENCES buyers(buyer_id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(category_id) ON DELETE SET NULL,
    amount NUMERIC(10,2), 
    -- discount_price NUMERIC(15,2) DEFAULT 0.00, 
    currency VARCHAR(3) CHECK (currency IN ('USD', 'EUR', 'INR', 'GBP')),
    -- tax_rate DECIMAL(5,2) DEFAULT 0.00,
    -- total_price_with_tax NUMERIC(15,2),
    -- total_price_with_tax NUMERIC(15,2) GENERATED ALWAYS AS 
    --     ((base_price - COALESCE(discount_price, 0)) * (1 + tax_rate/100)) STORED,
    payment_method TEXT NOT NULL,
    payment_status TEXT CHECK (payment_status IN ('pending', 'successful', 'failed', 'refunded')) DEFAULT 'pending',
    invoice_url TEXT, 
    created_at TIMESTAMP DEFAULT NOW(),
     updated_at TIMESTAMP
);

CREATE VIEW buyers_active_category AS
SELECT
    category_id,
    buyer_id,
    created_at AS start_date,
    created_at + INTERVAL '30 days' AS end_date
FROM buyer_payments
WHERE payment_status = 'successful'
AND created_at + INTERVAL '30 days' > NOW();


-- CREATE OR REPLACE FUNCTION calculate_total_price()
-- RETURNS TRIGGER AS $$
-- BEGIN
--     NEW.total_price_with_tax := (NEW.base_total_price - COALESCE(NEW.discount_price, 0)) * (1 + NEW.tax_rate / 100);
--     RETURN NEW;
-- END;
-- $$ LANGUAGE plpgsql;

-- CREATE TRIGGER update_total_price_seller
-- BEFORE INSERT OR UPDATE ON seller_payments
-- FOR EACH ROW
-- EXECUTE FUNCTION calculate_total_price();

-- CREATE TRIGGER update_total_price_buyer
-- BEFORE INSERT OR UPDATE ON buyer_payments
-- FOR EACH ROW
-- EXECUTE FUNCTION calculate_total_price();


CREATE INDEX idx_seller_transaction ON seller_payments(transaction_id);
CREATE INDEX idx_buyer_transaction ON buyer_payments(transaction_id);


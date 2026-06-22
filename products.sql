CREATE TABLE IF NOT EXISTS variants_list(
    variant_list_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    seller_id UUID REFERENCES sellers(seller_id) ON DELETE CASCADE,
    updated_at TIMESTAMP
);
CREATE TABLE IF NOT EXISTS variants_list_data(
    key_text TEXT NOT NULL,
    value TEXT NOT NULL,
    seller_id UUID REFERENCES sellers(seller_id) ON DELETE CASCADE,
    variant_list_id UUID REFERENCES variants_list(variant_list_id) ON DELETE CASCADE,
    PRIMARY KEY (value, seller_id, variant_list_id)
);


CREATE TABLE IF NOT EXISTS products (
    product_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- Unique product identifier
    seller_id UUID REFERENCES sellers(seller_id) ON DELETE CASCADE, -- Links to seller
    product_name VARCHAR(255) NOT NULL, -- Product title
    description TEXT, -- Long description for the product
    short_description VARCHAR(500), -- Short summary for quick previews
    search_vector tsvector 
    GENERATED ALWAYS AS (to_tsvector('english', product_name || ' ' || description)) STORED,
    features JSON,
    specifications JSON,

    -- Categorization
    category_id UUID REFERENCES categories(category_id) ON DELETE SET NULL, -- Primary category
    additional_categories UUID[], -- Other linked categories

    -- Product Metadata
    sku VARCHAR(100) UNIQUE, -- Unique Stock Keeping Unit
    brand VARCHAR(100), -- Product brand
    model_number VARCHAR(100), -- Manufacturer’s model number
    variant_list_id UUID REFERENCES variants_list(variant_list_id) ON DELETE SET NULL,
    -- barcode VARCHAR(50) UNIQUE, -- UPC, EAN, or ISBN

    --  
    base_price NUMERIC(15,2) NOT NULL, -- Default product price
    discount_price NUMERIC(15,2), -- Discounted price (if any)
    currency VARCHAR(3) DEFAULT 'USD', -- Currency (ISO 4217)
    tax_rate DECIMAL(5,2) DEFAULT 0.00, -- Tax percentage
    price_with_tax NUMERIC(15,2),
    -- price_with_tax NUMERIC(15,2) GENERATED ALWAYS AS ((base_price-discount_price) * (1 + tax_rate/100)) STORED, -- Auto-calculated price

    -- Stock & Inventory
    stock_quantity INT DEFAULT 0, -- Number of items available
    min_order_quantity INT DEFAULT 1, -- Minimum purchase quantity
    max_order_quantity INT, -- Maximum quantity a buyer can purchase
    lead_time_days INT DEFAULT 7, -- Average fulfillment time in days

    -- Shipping & Logistics
    weight DECIMAL(10,2), -- Weight in kg
    dimensions JSON, -- JSON object (e.g., { "length": 10, "width": 5, "height": 3, "unit": "cm" })
    shipping_methods TEXT[], -- Available shipping methods (e.g., ['standard', 'express', 'same-day'])
    free_shipping BOOLEAN DEFAULT FALSE, -- Free shipping eligibility

    -- Images & Media
    primary_image TEXT, -- Main product image URL
    additional_images TEXT[], -- Array of image URLs
    video_url TEXT, -- Optional product video demo

    -- Moderation & Compliance
    is_verified BOOLEAN DEFAULT FALSE, -- Admin-approved product?
    approval_status TEXT CHECK (approval_status IN ('pending', 'approved', 'rejected')) DEFAULT 'pending',
    rejection_reason TEXT, -- Reason for rejection if applicable
    warranty_period VARCHAR(50), -- Warranty details (e.g., "1 Year Manufacturer Warranty")

    -- Performance Tracking
    total_sales INT DEFAULT 0, -- Number of units sold
    avg_rating DECIMAL(3,2) DEFAULT 0.00, -- Average customer rating
    total_reviews INT DEFAULT 0, -- Number of reviews

    -- Soft Delete & Meta Information
    status TEXT CHECK (status IN ('active', 'inactive', 'banned')) DEFAULT 'inactive',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS product_variants (
    variant_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- Unique variant identifier
    product_id UUID REFERENCES products(product_id) ON DELETE CASCADE, -- Links to main product
    variant_list_id UUID REFERENCES variants_list(variant_list_id) ON DELETE SET NULL, -- Links to main product
    sku VARCHAR(100) UNIQUE NOT NULL, -- Unique SKU for variant
    variant_meta JSON,
    base_price NUMERIC(15,2) NOT NULL, -- Variant price
    discount_price NUMERIC(15,2), -- Discounted price (if any)
    currency VARCHAR(3) DEFAULT 'USD', -- Currency (ISO 4217)
    tax_rate DECIMAL(5,2) DEFAULT 0.00, -- Tax percentage
    price_with_tax NUMERIC(15,2),
    -- price_with_tax NUMERIC(15,2) GENERATED ALWAYS AS ((base_price-discount_price) * (1 + tax_rate/100)) STORED, -- Auto-calculated price
    stock_quantity INT DEFAULT 0, -- Stock availability
    images TEXT[], -- Variant-specific images
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);


-- CREATE TABLE IF NOT EXISTS product_categories (
--     product_id UUID REFERENCES products(product_id) ON DELETE CASCADE,
--     category_id UUID REFERENCES categories(category_id) ON DELETE CASCADE,
--     PRIMARY KEY (product_id, category_id)
-- );

CREATE OR REPLACE FUNCTION calculate_price_with_tax()
RETURNS TRIGGER AS $$
BEGIN
    NEW.price_with_tax := (NEW.base_price - COALESCE(NEW.discount_price, 0)) * (1 + NEW.tax_rate / 100);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_price_with_tax_products
BEFORE INSERT OR UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION calculate_price_with_tax();

CREATE TRIGGER update_price_with_tax_variants
BEFORE INSERT OR UPDATE ON product_variants
FOR EACH ROW
EXECUTE FUNCTION calculate_price_with_tax();

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_updated_at_products
BEFORE UPDATE ON products
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trigger_updated_at_variants
BEFORE UPDATE ON product_variants
FOR EACH ROW EXECUTE FUNCTION set_updated_at();


-- Index foreign keys for fast lookups
CREATE INDEX idx_variants_list_seller ON variants_list(seller_id);
CREATE INDEX idx_variants_list_data_variant ON variants_list_data(variant_list_id);
CREATE INDEX idx_variants_list_data_seller ON variants_list_data(seller_id);

CREATE INDEX idx_products_seller ON products(seller_id);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_variants_list ON products(variant_list_id);

CREATE INDEX idx_product_variants_product ON product_variants(product_id);
CREATE INDEX idx_product_variants_sku ON product_variants(sku);
CREATE INDEX idx_product_variants_variants_list ON product_variants(variant_list_id);
CREATE INDEX idx_products_search ON products USING GIN(search_vector);




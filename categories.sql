CREATE TABLE IF NOT EXISTS categories (
    category_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- Scalable unique ID
    name VARCHAR(255) NOT NULL, -- Category name
    description TEXT,
    parent_id UUID NULL, -- Parent category reference (NULL for top-level categories)
    depth INT DEFAULT 1,
    path TEXT, -- Tracks category depth level (1 = Parent, 2 = Sub, etc.)
    -- path TEXT GENERATED ALWAYS AS (
    --     CASE 
    --         WHEN parent_id IS NULL THEN '/' || category_id
    --         ELSE (SELECT path FROM categories WHERE category_id = parent_id) || '/' || category_id
    --     END
    -- ) STORED, -- Hierarchical path for easy querying
    seller_subscription_price DECIMAL(10,2) DEFAULT NULL, -- Price for listing at the last level
    buyer_enquiry_price DECIMAL(10,2) DEFAULT NULL,
    is_leaf BOOLEAN DEFAULT false, -- Price for listing at the last level
    -- is_leaf BOOLEAN GENERATED ALWAYS AS (
    --     NOT EXISTS (SELECT 1 FROM categories c WHERE c.parent_id = categories.category_id)
    -- ) STORED,
    form_id UUID REFERENCES form_templates(form_id) ON DELETE SET NULL,
    stripe_seller_product_id TEXT,
    stripe_seller_monthly_price_id TEXT,
    stripe_seller_yearly_price_id  TEXT,
    stripe_buyer_product_id TEXT,
    stripe_buyer_onetime_price_id TEXT,
    meta_title TEXT,
    meta_description TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE OR REPLACE FUNCTION update_is_leaf() RETURNS TRIGGER AS $$
BEGIN
    -- If inserting a category with a parent, mark parent as non-leaf
    IF TG_OP = 'INSERT' THEN
        UPDATE categories SET is_leaf = FALSE WHERE category_id = NEW.parent_id;
    END IF;

    -- If deleting a category, check if the parent has other children
    IF TG_OP = 'DELETE' THEN
        IF (SELECT COUNT(*) FROM categories WHERE parent_id = OLD.parent_id) = 0 THEN
            UPDATE categories SET is_leaf = TRUE WHERE category_id = OLD.parent_id;
        END IF;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Attach the trigger to update 'is_leaf' on INSERT and DELETE
CREATE TRIGGER category_is_leaf_trigger
AFTER INSERT OR DELETE ON categories
FOR EACH ROW EXECUTE FUNCTION update_is_leaf();

CREATE OR REPLACE FUNCTION update_category_path()
RETURNS TRIGGER AS $$
BEGIN
    NEW.path := CASE 
        WHEN NEW.parent_id IS NULL THEN '/' || NEW.category_id
        ELSE (SELECT path FROM categories WHERE category_id = NEW.parent_id) || '/' || NEW.category_id
    END;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_category_path
BEFORE INSERT OR UPDATE ON categories
FOR EACH ROW EXECUTE FUNCTION update_category_path();

CREATE INDEX idx_categories_parent ON categories(parent_id);


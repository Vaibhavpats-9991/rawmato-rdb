CREATE TABLE IF NOT EXISTS form_templates (
    form_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT,
    description TEXT,
    meta JSON,
    created TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS form_template_fields (
    form_id UUID REFERENCES form_templates(form_id) ON DELETE CASCADE,
    key_text TEXT,
    field_type VARCHAR(12) DEFAULT 'text',
    required boolean DEFAULT FALSE,
    sequence SMALLINT NOT NULL default 0,
    meta JSON,
    PRIMARY KEY(form_id,key_text)
);

CREATE INDEX idx_form_templates_name ON form_templates(name);
CREATE INDEX idx_form_fields_form_id ON form_template_fields(form_id);


CREATE TABLE IF NOT EXISTS enquiries (
    enquiry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    buyer_id UUID REFERENCES buyers(buyer_id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(product_id) ON DELETE CASCADE,
    seller_id UUID REFERENCES sellers(seller_id) ON DELETE CASCADE,
    form_id UUID REFERENCES form_templates(form_id),
    category_id UUID,
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    meta JSON,
    created_at TIMESTAMP DEFAULT NOW(),
    FOREIGN KEY (category_id) REFERENCES categories (category_id) ON DELETE SET NULL
);

CREATE VIEW enquiry_user_view AS
SELECT
    e.*,
    u.full_name AS buyer_name,
    u.email AS buyer_email,
    u.phone AS buyer_phone
FROM enquiries AS e
JOIN users AS u ON u.user_id = e.user_id;

CREATE INDEX idx_enquiries_buyer ON enquiries(buyer_id);
CREATE INDEX idx_enquiries_product ON enquiries(product_id);
CREATE INDEX idx_enquiries_seller ON enquiries(seller_id);
CREATE INDEX idx_enquiries_category ON enquiries(category_id);
CREATE INDEX idx_enquiries_user ON enquiries(user_id);
CREATE INDEX idx_enquiries_created ON enquiries(created);
-- CREATE INDEX idx_enquiries_meta ON enquiries USING GIN(meta);


CREATE TABLE IF NOT EXISTS form_data (
    form_id UUID REFERENCES form_templates(form_id) ON DELETE CASCADE,
    enquiry_id UUID REFERENCES enquiries(enquiry_id) ON DELETE CASCADE,
    key_text TEXT,
    field_type VARCHAR(12),
    data TEXT,
    meta JSON,
    PRIMARY KEY(enquiry_id, form_id, key_text),
    FOREIGN KEY (key_text, form_id) REFERENCES form_template_fields(key_text, form_id) ON DELETE CASCADE
);

CREATE INDEX idx_form_data_enquiry ON form_data(enquiry_id);
CREATE INDEX idx_form_data_form ON form_data(form_id);
CREATE INDEX idx_form_data_key_text ON form_data(key_text);
-- CREATE INDEX idx_form_data_meta ON form_data USING GIN(meta);

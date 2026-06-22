CREATE TABLE IF NOT EXISTS bank_loan_enquiry (
    enquiry_id UUID DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    user_type TEXT CHECK (user_type IN ('buyer', 'seller')) DEFAULT 'buyer',
    enquiry_status TEXT CHECK (enquiry_status IN ('active', 'inactive')) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    meta JSONB,
    PRIMARY KEY (enquiry_id,user_id)
);

CREATE OR REPLACE VIEW user_loan_enquiry_view AS
SELECT
    u.user_id,
    u.email,
    u.phone,
    u.first_name,
    u.last_name,
    u.full_name,
    u.profile_picture,
    u.role,
    u.permission_level,
    u.country_code,
    u.preferred_language,
    u.timezone,
    u.currency,
    u.email_verified,
    u.phone_verified,
    u.last_login,
    u.mfa_enabled,
    u.terms_accepted,
    u.marketing_opt_in,
    u.data_consent_given,
    u.created_at AS user_created_at,
    u.updated_at AS user_updated_at,

    -- Loan Enquiry Info
    e.enquiry_id,
    e.user_type,
    e.enquiry_status,
    e.created_at AS enquiry_created_at,
    e.updated_at AS enquiry_updated_at,
    e.meta AS enquiry_meta

FROM users u
JOIN bank_loan_enquiry e
    ON u.user_id = e.user_id
WHERE u.deleted_at IS NULL
  AND (e.deleted_at IS NULL OR e.deleted_at IS NULL);


CREATE INDEX idx_bank_loan_enquiry_user_id ON bank_loan_enquiry (user_id);
CREATE INDEX idx_bank_loan_enquiry_user_status ON bank_loan_enquiry (user_id, enquiry_status);

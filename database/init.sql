-- Transfer Pricing Platform Database Schema
-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "timescaledb";
CREATE EXTENSION IF NOT EXISTS "vector";

-- Entities table
CREATE TABLE entities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    legal_name VARCHAR(255) NOT NULL,
    trade_name VARCHAR(255),
    country_code CHAR(3) NOT NULL,
    tax_id VARCHAR(50),
    entity_type VARCHAR(50), -- 'distributor', 'manufacturer', 'service_provider', 'R&D'
    industry_code VARCHAR(10), -- NAICS/SIC
    fiscal_year_end DATE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB,
    UNIQUE(tax_id, country_code)
);

-- Financial statements (time-series optimized)
CREATE TABLE financial_statements (
    id UUID DEFAULT uuid_generate_v4(),
    entity_id UUID REFERENCES entities(id) ON DELETE CASCADE,
    fiscal_year INTEGER NOT NULL,
    fiscal_period VARCHAR(20), -- 'Q1', 'Q2', 'Q3', 'Q4', 'ANNUAL'
    revenue DECIMAL(20,2),
    operating_profit DECIMAL(20,2),
    operating_assets DECIMAL(20,2),
    operating_expenses DECIMAL(20,2),
    capex DECIMAL(20,2),
    employee_count INTEGER,
    r_and_d_expense DECIMAL(20,2),
    marketing_expense DECIMAL(20,2),
    currency CHAR(3) DEFAULT 'USD',
    pli_calculated JSONB, -- Profit Level Indicators
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id, fiscal_year)
);

-- Convert to hypertable for time-series performance
SELECT create_hypertable('financial_statements', 'fiscal_year', 
    chunk_time_interval => 1,  -- 1 year chunks
    if_not_exists => TRUE
);

-- Create indexes for fast queries
CREATE INDEX idx_financial_entity_year ON financial_statements(entity_id, fiscal_year);
CREATE INDEX idx_financial_currency ON financial_statements(currency);

-- TP Analysis Results
CREATE TABLE tp_analysis (
    id UUID DEFAULT uuid_generate_v4(),
    entity_id UUID REFERENCES entities(id),
    fiscal_year INTEGER NOT NULL,
    tp_method VARCHAR(50), -- 'TNMM', 'CUP', 'RPM', 'CPM', 'PSM'
    comparable_set UUID[],
    interquartile_range NUMRANGE,
    median DECIMAL(20,2),
    arm_length_range NUMRANGE,
    adjustment_amount DECIMAL(20,2),
    risk_score INTEGER, -- 0-1000
    risk_level VARCHAR(20), -- 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'
    analysis_details JSONB,
    created_by UUID,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    valid_until TIMESTAMPTZ,
    PRIMARY KEY (id, fiscal_year)
);

-- FAR Analysis Results
CREATE TABLE far_analysis (
    id UUID DEFAULT uuid_generate_v4(),
    entity_id UUID REFERENCES entities(id),
    fiscal_year INTEGER NOT NULL,
    functions JSONB, -- List of functions with risk ratings
    assets JSONB,
    risks JSONB,
    entity_role VARCHAR(50),
    confidence_score DECIMAL(5,2),
    source_documents JSONB, -- References to uploaded documents
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Documents storage metadata
CREATE TABLE documents (
    id UUID DEFAULT uuid_generate_v4(),
    entity_id UUID REFERENCES entities(id),
    document_type VARCHAR(50), -- 'financial_statement', 'agreement', 'intercompany_contract'
    document_name VARCHAR(255),
    minio_path VARCHAR(500),
    file_hash VARCHAR(64),
    extraction_status VARCHAR(20),
    extracted_data JSONB,
    uploaded_by UUID,
    uploaded_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    version INTEGER DEFAULT 1
);

-- Audit log (immutable)
CREATE TABLE audit_log (
    id BIGSERIAL PRIMARY KEY,
    entity_type VARCHAR(50),
    entity_id UUID,
    action VARCHAR(20),
    old_value JSONB,
    new_value JSONB,
    changed_by UUID,
    changed_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    ip_address INET,
    user_agent TEXT
);

-- Create hypertable for audit log
SELECT create_hypertable('audit_log', 'changed_at', if_not_exists => TRUE);

-- Create views for common queries
CREATE VIEW entity_risk_summary AS
SELECT 
    e.id,
    e.legal_name,
    e.country_code,
    MAX(t.created_at) as last_analysis_date,
    t.risk_level,
    t.risk_score,
    t.adjustment_amount
FROM entities e
LEFT JOIN tp_analysis t ON e.id = t.entity_id
WHERE t.created_at = (
    SELECT MAX(created_at) 
    FROM tp_analysis t2 
    WHERE t2.entity_id = e.id
)
GROUP BY e.id, e.legal_name, e.country_code, t.risk_level, t.risk_score, t.adjustment_amount;

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_entities_updated_at BEFORE UPDATE ON entities
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_financial_updated_at BEFORE UPDATE ON financial_statements
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create user and permissions
CREATE USER tp_app WITH PASSWORD 'App@2024Secure!';
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO tp_app;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO tp_app;

-- B2B Prospect Scoring Pipeline: Schema and SQL Queries
-- Regional Manufacturing & FMCG Buyer Prioritization

CREATE TABLE raw_b2b_leads (
    lead_id INT PRIMARY KEY,
    company_name VARCHAR(255),
    industry VARCHAR(100),
    annual_revenue_usd NUMERIC(15, 2),
    employee_count INT,
    monthly_procurement_vol_units INT,
    contact_email VARCHAR(255),
    region VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Staging & Deduplicated View
CREATE VIEW v_deduplicated_leads AS
SELECT DISTINCT ON (LOWER(TRIM(contact_email)))
    lead_id,
    TRIM(company_name) AS company_name,
    industry,
    annual_revenue_usd,
    employee_count,
    monthly_procurement_vol_units,
    LOWER(TRIM(contact_email)) AS contact_email,
    region,
    created_at
FROM raw_b2b_leads
ORDER BY LOWER(TRIM(contact_email)), created_at DESC;

-- Fit & Volume Scoring Query
SELECT 
    lead_id,
    company_name,
    industry,
    annual_revenue_usd,
    monthly_procurement_vol_units,
    -- Fit Score (0-50 based on industry & revenue)
    (CASE 
        WHEN industry IN ('Manufacturing', 'FMCG') THEN 25 
        ELSE 10 
     END + 
     CASE 
        WHEN annual_revenue_usd >= 10000000 THEN 25
        WHEN annual_revenue_usd >= 2500000 THEN 15
        ELSE 5
     END) AS fit_score,
    -- Volume Score (0-50 based on procurement volume)
    (CASE 
        WHEN monthly_procurement_vol_units >= 50000 THEN 50
        WHEN monthly_procurement_vol_units >= 10000 THEN 30
        WHEN monthly_procurement_vol_units >= 2000 THEN 15
        ELSE 5
     END) AS volume_score,
    -- Total Score & Priority Assignment
    ((CASE WHEN industry IN ('Manufacturing', 'FMCG') THEN 25 ELSE 10 END + 
      CASE WHEN annual_revenue_usd >= 10000000 THEN 25 WHEN annual_revenue_usd >= 2500000 THEN 15 ELSE 5 END) + 
     (CASE WHEN monthly_procurement_vol_units >= 50000 THEN 50 WHEN monthly_procurement_vol_units >= 10000 THEN 30 WHEN monthly_procurement_vol_units >= 2000 THEN 15 ELSE 5 END)) AS total_prospect_score,
    CASE 
        WHEN ((CASE WHEN industry IN ('Manufacturing', 'FMCG') THEN 25 ELSE 10 END + 
               CASE WHEN annual_revenue_usd >= 10000000 THEN 25 WHEN annual_revenue_usd >= 2500000 THEN 15 ELSE 5 END) + 
              (CASE WHEN monthly_procurement_vol_units >= 50000 THEN 50 WHEN monthly_procurement_vol_units >= 10000 THEN 30 WHEN monthly_procurement_vol_units >= 2000 THEN 15 ELSE 5 END)) >= 75 THEN 'Tier 1 - High Priority'
        WHEN ((CASE WHEN industry IN ('Manufacturing', 'FMCG') THEN 25 ELSE 10 END + 
               CASE WHEN annual_revenue_usd >= 10000000 THEN 25 WHEN annual_revenue_usd >= 2500000 THEN 15 ELSE 5 END) + 
              (CASE WHEN monthly_procurement_vol_units >= 50000 THEN 50 WHEN monthly_procurement_vol_units >= 10000 THEN 30 WHEN monthly_procurement_vol_units >= 2000 THEN 15 ELSE 5 END)) >= 45 THEN 'Tier 2 - Medium Priority'
        ELSE 'Tier 3 - Low Priority'
    END AS priority_tier
FROM v_deduplicated_leads
ORDER BY total_prospect_score DESC;

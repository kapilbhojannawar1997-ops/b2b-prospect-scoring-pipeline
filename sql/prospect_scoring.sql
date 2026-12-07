-- B2B Prospect Scoring and Deduplication Query

WITH deduplicated_leads AS (
    SELECT 
        lead_id,
        company_name,
        industry,
        annual_revenue_usd,
        employee_count,
        monthly_procurement_vol_units,
        contact_email,
        region,
        ROW_NUMBER() OVER (
            PARTITION BY LOWER(TRIM(contact_email)), LOWER(TRIM(company_name))
            ORDER BY lead_id DESC
        ) AS row_num
    FROM raw_leads
),
scored_leads AS (
    SELECT
        lead_id,
        company_name,
        industry,
        annual_revenue_usd,
        employee_count,
        monthly_procurement_vol_units,
        contact_email,
        region,
        -- Weighted scoring model
        (
            CASE WHEN annual_revenue_usd > 10000000 THEN 30 ELSE 10 END +
            CASE WHEN employee_count > 500 THEN 25 ELSE 10 END +
            CASE WHEN monthly_procurement_vol_units > 5000 THEN 25 ELSE 10 END +
            CASE WHEN region IN ('North America', 'Europe', 'APAC') THEN 20 ELSE 5 END
        ) AS composite_score
    FROM deduplicated_leads
    WHERE row_num = 1
)
SELECT 
    lead_id,
    company_name,
    industry,
    annual_revenue_usd,
    employee_count,
    monthly_procurement_vol_units,
    contact_email,
    region,
    composite_score,
    CASE 
        WHEN composite_score >= 80 THEN 'Tier 1 - High Priority'
        WHEN composite_score >= 50 THEN 'Tier 2 - Medium Priority'
        ELSE 'Tier 3 - Nurture'
    END AS prospect_tier
FROM scored_leads
ORDER BY composite_score DESC;

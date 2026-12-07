import pandas as pd
import numpy as np

# Read raw leads data
df = pd.read_csv('data/raw_leads.csv')

# Strip/standardize text fields
for col in df.select_dtypes(include=['object']).columns:
    df[col] = df[col].astype(str).str.strip()

if 'contact_email' in df.columns:
    df['contact_email'] = df['contact_email'].str.lower()

# Deduplicate records by company_name and contact_email
df = df.drop_duplicates(subset=['company_name', 'contact_email']).reset_index(drop=True)

# Helper function for min-max normalization
def min_max(s):
    return (s - s.min()) / (s.max() - s.min()) if s.max() > s.min() else 0.0

# Compute min-max normalized weighted lead_score
p_norm = min_max(df['procurement_vol'])
r_norm = min_max(df['revenue'])
e_norm = min_max(df['employee_count'])

df['lead_score'] = 0.45 * p_norm + 0.35 * r_norm + 0.20 * e_norm

# Assign High / Medium / Low priority tiers
conditions = [
    df['lead_score'] >= 0.66,
    (df['lead_score'] >= 0.33) & (df['lead_score'] < 0.66),
    df['lead_score'] < 0.33
]
df['priority_tier'] = np.select(conditions, ['High', 'Medium', 'Low'], default='Low')

# Export to csv
df.to_csv('data/scored_leads.csv', index=False)

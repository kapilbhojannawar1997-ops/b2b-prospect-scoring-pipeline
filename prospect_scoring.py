"""
B2B Lead & Account Prospecting Pipeline
Author: kapilbhojannawar1997-ops
Description: Cleaning, deduplication, fit/volume scoring, and prioritization for regional manufacturing and FMCG buyers.
"""

import pandas as pd
import numpy as np

def load_and_clean_data(file_path):
    """Load raw B2B leads data and perform initial cleaning and deduplication."""
    df = pd.read_csv(file_path)
    
    # Clean email and company name
    df['contact_email'] = df['contact_email'].astype(str).str.strip().str.lower()
    df['company_name'] = df['company_name'].astype(str).str.strip()
    
    # Deduplicate keeping the record with highest monthly procurement volume
    df_clean = df.sort_values(by='monthly_procurement_vol_units', ascending=False)
    df_clean = df_clean.drop_duplicates(subset=['contact_email'], keep='first')
    
    return df_clean

def calculate_fit_score(row):
    """Calculate Firmographic Fit Score (0 to 50)."""
    score = 0
    # Industry alignment
    if row['industry'] in ['Manufacturing', 'FMCG']:
        score += 25
    else:
        score += 10
        
    # Annual Revenue scoring
    rev = row.get('annual_revenue_usd', 0)
    if rev >= 10000000:
        score += 25
    elif rev >= 2500000:
        score += 15
    else:
        score += 5
        
    return score

def calculate_volume_score(row):
    """Calculate Procurement Volume Score (0 to 50)."""
    vol = row.get('monthly_procurement_vol_units', 0)
    if vol >= 50000:
        return 50
    elif vol >= 10000:
        return 30
    elif vol >= 2000:
        return 15
    else:
        return 5

def assign_priority_tier(total_score):
    """Assign priority tier based on total prospect score."""
    if total_score >= 75:
        return 'Tier 1 - High Priority'
    elif total_score >= 45:
        return 'Tier 2 - Medium Priority'
    else:
        return 'Tier 3 - Low Priority'

def run_pipeline(input_csv='sample_leads.csv'):
    df = load_and_clean_data(input_csv)
    df['fit_score'] = df.apply(calculate_fit_score, axis=1)
    df['volume_score'] = df.apply(calculate_volume_score, axis=1)
    df['total_score'] = df['fit_score'] + df['volume_score']
    df['priority_tier'] = df['total_score'].apply(assign_priority_tier)
    
    df_sorted = df.sort_values(by='total_score', ascending=False)
    print("=== B2B Lead Prospecting Summary ===")
    print(df_sorted[['company_name', 'industry', 'total_score', 'priority_tier']])
    return df_sorted

if __name__ == '__main__':
    run_pipeline()

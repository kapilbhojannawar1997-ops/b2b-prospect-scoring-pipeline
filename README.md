# B2B Lead & Account Prospecting Pipeline

A robust end-to-end B2B Lead and Account Prospecting Pipeline designed using SQL, Python (pandas), and Excel analytical workflows tailored for regional manufacturing and FMCG buyer prioritization.

## Overview
This repository provides a data-driven framework for segmenting, deduplicating, scoring, and prioritizing incoming sales leads and target accounts. It combines database schema definitions, SQL scoring queries, automated Python ETL/scoring scripts, and sample datasets to convert raw B2B leads into high-yield sales priorities.

## Repository Structure
- `README.md`: Overview and documentation of the pipeline.
- `schema_and_queries.sql`: SQL schema definition, views, and analytical queries for lead scoring and priority tiering.
- `prospect_scoring.py`: Python (pandas) data pipeline for data cleaning, deduplication, fit/volume scoring, and priority tier assignment.
- `sample_leads.csv`: Realistic sample B2B manufacturing and FMCG buyer lead dataset.

## Features & Methodology
1. **Deduplication & Data Normalization**: Cleans company names, normalizes email domains, and deduplicates lead records.
2. **Fit & Volume Scoring**: Evaluates company size, annual revenue, order volume capacity, and industry alignment (Manufacturing, FMCG).
3. **Priority Tiers**: Assigns leads into `Tier 1 (High)`, `Tier 2 (Medium)`, and `Tier 3 (Low)` based on combined fit and volume scores.

## Usage
Run the Python pipeline script:
```bash
python prospect_scoring.py
```

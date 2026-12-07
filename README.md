# B2B Prospect Scoring Pipeline

## Overview
This repository contains an end-to-end data pipeline for B2B prospect lead scoring, deduplication, and prioritization. The system processes raw lead datasets, applies demographic and behavioral scoring models, and outputs ranked sales prospect lists.

## B2B Lead Scoring Methodology
Leads are evaluated across multiple criteria:
- **Firmographics**: Annual revenue, employee count, and industry vertical alignment.
- **Volume & Intent**: Monthly procurement volume (units) and regional priority.
- **Scoring Rules**:
  - High Annual Revenue (>$10M): +30 pts
  - Employee Count (>500): +25 pts
  - Monthly Procurement Volume (>5,000 units): +25 pts
  - Priority Regions: +20 pts

## Folder Structure
- `data/raw_leads.csv`: Raw B2B lead dataset containing company details, revenue, employee count, procurement volume, and region.
- `sql/prospect_scoring.sql`: SQL scripts for lead deduplication and composite weighted prospect scoring.
- `README.md`: Project documentation and workflow details.

## SQL & Python Workflow
1. **Data Ingestion**: Load raw CSV lead data into the SQL database.
2. **Deduplication**: Perform SQL window function deduplication on company email and ID.
3. **Scoring & Classification**: Run weighted scoring logic to assign lead scores and tiers (Tier 1 High Priority, Tier 2 Medium, Tier 3 Nurture).
4. **CRM Sync**: Export scored Tier 1 prospects for direct sales outreach.

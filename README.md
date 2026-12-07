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

## Python ETL Pipeline

### Prerequisites
Install the required dependencies using pandas and numpy:
```bash
pip install pandas numpy
```

### Usage
Run the Python ETL pipeline script `src/prospect_etl.py`:
```bash
python src/prospect_etl.py
```

### Input and Output File Paths
- **Input File**: `data/raw_leads.csv`
- **Output File**: `data/scored_leads.csv`

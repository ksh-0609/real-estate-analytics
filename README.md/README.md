# Real Estate Portfolio Analytics | SQL + Python + Power BI
## Built to mirror KPIs tracked by property management platforms 
---

## Problem statement
A multi-property residential portfolio across 5 Indian cities needs analytics
to track occupancy, collect rent efficiently, reduce tenant churn, and
control maintenance costs. This project answers 8 key operational questions
using SQL, Python, and Power BI.

## Key findings  ← USE YOUR REAL NUMBERS
- Occupancy in [city] at X% — below the 90% industry target
- Y% of leases expire within 60 days — concentration risk of ₹Z/month
- AC Repair has highest MTTR at N days — linked to 68% churn in affected units
- Top 20% of properties generate 74% of portfolio revenue


## Tools used
Python (Pandas, Matplotlib, Seaborn, Plotly, Faker) | MySQL | Power BI

## Database design
6 normalized tables: properties, units, tenants, leases, rent_payments, maintenance

## How to run
1. pip install pandas numpy matplotlib seaborn plotly faker sqlalchemy pymysql
2. Run notebooks in order: 01 → 02 → 03
3. Import sql/01_schema.sql into MySQL Workbench
4. Open dashboard/real_estate_dashboard.pbix in Power BI Desktop
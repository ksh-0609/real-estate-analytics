# Real Estate Portfolio Analytics
### Built to mirror KPIs tracked by property management platforms

---

## Project Overview
An end-to-end data analytics project simulating a 1,200-unit residential
portfolio across 5 Indian cities. Covers the full analytics lifecycle:
data generation → SQL analysis → Python EDA → Power BI dashboard.

Designed specifically for the property management software domain.

---

## Business Problem
A property management company managing 20 residential properties across
Pune, Mumbai, Bangalore, Hyderabad, and Chennai needs a centralized
analytics system to answer:

- Which properties are underperforming on occupancy?
- How much revenue is being lost to vacant units daily?
- Which tenants are at risk of churning or defaulting?
- When will units become vacant and how do we prevent it?
- Which maintenance categories are causing tenant dissatisfaction?

---

## Objectives
- Track portfolio-level KPIs: occupancy rate, NOI, collection rate
- Identify lease expiration risk before vacancies occur
- Analyze rent delinquency by aging bucket
- Measure maintenance efficiency (MTTR by category)
- Score tenant payment behaviour for renewal decisions
- Deliver role-based Power BI dashboard for 3 stakeholder types

---

## Tech Stack
| Tool | Purpose |
|---|---|
| Python 3.11 | Data generation, cleaning, EDA |
| Pandas, NumPy | Data manipulation |
| Matplotlib, Seaborn, Plotly | Visualizations |
| Faker (en_IN) | Synthetic data generation |
| MySQL 8.0 | Relational database + SQL analysis |
| SQLAlchemy + PyMySQL | Python → MySQL connection |
| Power BI Desktop | Interactive dashboard |
| GitHub | Version control + portfolio hosting |

---

## Data Model — 6 Normalized Tables
properties → units → leases → rent_payments
                   → maintenance
                   → tenants

All tables in Third Normal Form (3NF).
Dataset: ~1,200 units, ~1,000 active leases, ~12,000 payment records.

---

## SQL Analysis — 10 Queries
| # | Business Question | Techniques |
|---|---|---|
| 1 | Occupancy rate by city | CASE WHEN, GROUP BY, percentage |
| 2 | NOI per property | Double CTE, multi-table JOIN |
| 3 | Lease expiry pipeline | DATEDIFF, urgency CASE WHEN |
| 4 | Rent delinquency aging | NULL filter, aging buckets |
| 5 | Tenant churn by city/BHK | CTE, churn rate % |
| 6 | Revenue per sq ft ranked | RANK() window function |
| 7 | Maintenance MTTR | AVG DATEDIFF, open count |
| 8 | MoM collection rate | CTE + LAG() window function |
| 9 | Vacancy duration + loss | DATEDIFF, LEFT JOIN |
| 10 | NOI performance quartiles | NTILE(4) window function |

---

## Power BI Dashboard — 4 Pages
- **P1 Executive Overview**: Portfolio-level KPIs with trend indicators
- **P2 Occupancy & Revenue**: Property-level drill-down, vacancy loss
- **P3 Tenant & Lease Risk**: Delinquency aging, lease pipeline, churn
- **P4 Maintenance Operations**: MTTR, open tickets, cost trend

---

## Key KPIs Tracked
- Occupancy Rate (target: 90%)
- Monthly Vacancy Revenue Loss (₹)
- Rent Collection Rate (%)
- Net Operating Income (NOI) by property
- Leases Expiring within 30/60/90 days
- Mean Time to Resolve (MTTR) by maintenance category
- Tenant Payment Risk Score (1–5)

---

## Key Business Insights
1. Portfolio occupancy at 84.8% — 5.2% below the 90% industry target
2. Monthly vacancy loss: ₹[YOUR NUMBER] across [N] vacant units
3. AC Repair has highest MTTR at ~9.7 days — correlated with churn
4. 34% of active leases expiring within 60 days — ₹12L revenue at risk
5. Tenant payment scoring reveals [X]% of tenants in High-Risk category

---

## Project Architecture
Data Generation (Python/Faker)
        ↓
MySQL Database (6 tables, 3NF)
        ↓
SQL Analysis (10 business queries)
        ↓
Python EDA (cleaning, 8 charts, KPI analysis)
        ↓
Power BI Dashboard (4 pages, role-based views)
        ↓
GitHub Portfolio


## Folder Structure
real-estate-analytics/
├── data/generated/     # 6 CSV files
├── notebooks/          # 2 Jupyter notebooks
├── sql/                # schema + 10 queries + stored procedure
├── visualizations/     # 8 chart PNGs
├── dashboard/          # Power BI .pbix file
├── report/             # Executive summary PDF
└── README.md

---

## Skills Demonstrated
SQL: JOINs, CTEs, Window Functions (RANK, LAG, NTILE), CASE WHEN,
     DATEDIFF, Subqueries, Stored Procedures, Aggregations
Python: Pandas, NumPy, Matplotlib, Seaborn, Plotly, Faker, ReportLab
Power BI: DAX measures, Relationships, Conditional formatting,
          Role-based pages, Drill-through, Slicers
Domain: Occupancy analytics, NOI, Lease management, Rent delinquency,
        Property management KPIs, Yardi Voyager domain knowledge

---

## Future Improvements
- Automate monthly report generation with Python scheduler
- Add geospatial map visual for portfolio geographic distribution
- Integrate rent price optimization model using regression
- Build Apache Airflow pipeline for automated data refresh

---
*Domain: Property Management Software 

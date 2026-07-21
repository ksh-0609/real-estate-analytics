-- ============================================
-- REAL ESTATE PORTFOLIO ANALYTICS — 8 QUERIES
-- ============================================

USE property_analytics;

-- -----------------------------------------------
-- Query 1
-- Business question: What is the occupancy rate per city?
-- Technique: CASE WHEN + percentage calculation + GROUP BY
-- -----------------------------------------------
SELECT
  p.city,
  COUNT(u.unit_id)                                          AS total_units,
  SUM(CASE WHEN u.status = 'Occupied' THEN 1 ELSE 0 END)   AS occupied_units,
  SUM(CASE WHEN u.status = 'Vacant'   THEN 1 ELSE 0 END)   AS vacant_units,
  ROUND(
    SUM(CASE WHEN u.status = 'Occupied' THEN 1 ELSE 0 END)
    * 100.0 / COUNT(u.unit_id), 1
  )                                                         AS occupancy_rate_pct
FROM properties p
JOIN units u ON p.property_id = u.property_id
GROUP BY p.city
ORDER BY occupancy_rate_pct DESC;


-- -----------------------------------------------
-- Query 2
-- Business question: Which properties are most and least profitable?
-- Technique: Double CTE — NOI = rent collected minus maintenance cost
-- -----------------------------------------------
WITH rent_collected AS (
  SELECT
    u.property_id,
    SUM(rp.amount_paid) AS total_rent
  FROM rent_payments rp
  JOIN leases l ON rp.lease_id  = l.lease_id
  JOIN units  u ON l.unit_id    = u.unit_id
  WHERE rp.paid_date IS NOT NULL
  GROUP BY u.property_id
),
maintenance_cost AS (
  SELECT
    u.property_id,
    SUM(m.cost) AS total_opex
  FROM maintenance m
  JOIN units u ON m.unit_id = u.unit_id
  WHERE m.status = 'Closed'
  GROUP BY u.property_id
)
SELECT
  p.property_name,
  p.city,
  ROUND(rc.total_rent,  0)                        AS gross_rental_income,
  ROUND(mc.total_opex,  0)                        AS operating_expenses,
  ROUND(rc.total_rent - mc.total_opex, 0)         AS noi,
  ROUND(
    (rc.total_rent - mc.total_opex)
    / rc.total_rent * 100, 1
  )                                               AS noi_margin_pct
FROM properties p
JOIN rent_collected   rc ON p.property_id = rc.property_id
JOIN maintenance_cost mc ON p.property_id = mc.property_id
ORDER BY noi DESC;


-- -----------------------------------------------
-- Query 3
-- Business question: Which leases expire in next 90 days?
-- Technique: DATEDIFF + CASE WHEN urgency buckets
-- -----------------------------------------------
SELECT
  p.property_name,
  p.city,
  u.unit_number,
  u.bhk_type,
  t.name                                    AS tenant_name,
  l.end_date                                AS lease_expiry,
  DATEDIFF(l.end_date, CURDATE())           AS days_to_expiry,
  l.monthly_rent,
  CASE
    WHEN DATEDIFF(l.end_date, CURDATE()) <= 30 THEN 'URGENT — expires in 30 days'
    WHEN DATEDIFF(l.end_date, CURDATE()) <= 60 THEN 'High — expires in 60 days'
    WHEN DATEDIFF(l.end_date, CURDATE()) <= 90 THEN 'Medium — expires in 90 days'
  END                                       AS urgency_level
FROM leases l
JOIN units      u ON l.unit_id     = u.unit_id
JOIN properties p ON u.property_id = p.property_id
JOIN tenants    t ON l.tenant_id   = t.tenant_id
WHERE l.status = 'Active'
  AND DATEDIFF(l.end_date, CURDATE()) BETWEEN 0 AND 90
ORDER BY days_to_expiry ASC;


-- -----------------------------------------------
-- Query 4
-- Business question: Which tenants are overdue on rent?
-- Technique: WHERE paid_date IS NULL + aging buckets
-- -----------------------------------------------
SELECT
  t.name                                      AS tenant_name,
  p.property_name,
  u.unit_number,
  rp.due_date,
  rp.amount_due,
  DATEDIFF(CURDATE(), rp.due_date)            AS days_overdue,
  CASE
    WHEN DATEDIFF(CURDATE(), rp.due_date) <= 30  THEN '0–30 days'
    WHEN DATEDIFF(CURDATE(), rp.due_date) <= 60  THEN '31–60 days'
    WHEN DATEDIFF(CURDATE(), rp.due_date) <= 90  THEN '61–90 days'
    ELSE                                           '90+ days (critical)'
  END                                         AS aging_bucket
FROM rent_payments rp
JOIN leases     l  ON rp.lease_id   = l.lease_id
JOIN units      u  ON l.unit_id     = u.unit_id
JOIN properties p  ON u.property_id = p.property_id
JOIN tenants    t  ON l.tenant_id   = t.tenant_id
WHERE rp.paid_date IS NULL
  AND rp.due_date < CURDATE()
ORDER BY days_overdue DESC;


-- -----------------------------------------------
-- Query 5
-- Business question: Which city and BHK type loses tenants fastest?
-- Technique: CTE + GROUP BY + churn rate percentage
-- -----------------------------------------------
WITH tenant_tenure AS (
  SELECT
    p.city,
    u.bhk_type,
    l.status,
    DATEDIFF(
      COALESCE(l.end_date, CURDATE()),
      l.start_date
    ) / 30                          AS tenure_months
  FROM leases l
  JOIN units      u ON l.unit_id     = u.unit_id
  JOIN properties p ON u.property_id = p.property_id
)
SELECT
  city,
  bhk_type,
  COUNT(*)                                                          AS total_tenants,
  ROUND(AVG(tenure_months), 1)                                      AS avg_tenure_months,
  SUM(CASE WHEN status = 'Terminated' THEN 1 ELSE 0 END)           AS churned,
  ROUND(
    SUM(CASE WHEN status = 'Terminated' THEN 1 ELSE 0 END)
    * 100.0 / COUNT(*), 1
  )                                                                 AS churn_rate_pct
FROM tenant_tenure
GROUP BY city, bhk_type
ORDER BY churn_rate_pct DESC;


-- -----------------------------------------------
-- Query 6
-- Business question: Which properties generate the most rent per sq ft?
-- Technique: RANK() window function
-- -----------------------------------------------
SELECT
  p.property_name,
  p.city,
  ROUND(AVG(l.monthly_rent), 0)               AS avg_monthly_rent,
  ROUND(AVG(u.area_sqft), 0)                  AS avg_sqft,
  ROUND(AVG(l.monthly_rent / u.area_sqft), 2) AS rent_per_sqft,
  RANK() OVER (
    ORDER BY AVG(l.monthly_rent / u.area_sqft) DESC
  )                                            AS portfolio_rank
FROM leases l
JOIN units      u ON l.unit_id     = u.unit_id
JOIN properties p ON u.property_id = p.property_id
WHERE l.status = 'Active'
GROUP BY p.property_name, p.city
ORDER BY rent_per_sqft DESC;


-- -----------------------------------------------
-- Query 7
-- Business question: Which maintenance categories take longest to fix?
-- Technique: AVG DATEDIFF + open ticket count
-- -----------------------------------------------
SELECT
  category,
  COUNT(*)                                        AS total_tickets,
  SUM(CASE WHEN status != 'Closed' THEN 1 ELSE 0 END) AS open_tickets,
  ROUND(AVG(
    CASE WHEN resolved_date IS NOT NULL
    THEN DATEDIFF(resolved_date, raised_date)
    END
  ), 1)                                           AS avg_days_to_resolve,
  ROUND(AVG(cost), 0)                             AS avg_cost_per_ticket
FROM maintenance
GROUP BY category
ORDER BY avg_days_to_resolve DESC;


-- -----------------------------------------------
-- Query 8
-- Business question: Is rent collection improving month over month?
-- Technique: CTE + LAG() window function
-- -----------------------------------------------
WITH monthly_collection AS (
  SELECT
    DATE_FORMAT(due_date, '%Y-%m')      AS month,
    SUM(amount_due)                     AS total_due,
    SUM(amount_paid)                    AS total_collected,
    ROUND(
      SUM(amount_paid) * 100.0
      / SUM(amount_due), 1
    )                                   AS collection_rate_pct
  FROM rent_payments
  WHERE amount_due > 0
  GROUP BY month
)
SELECT *,
  LAG(collection_rate_pct) OVER (ORDER BY month)  AS prev_month_rate,
  ROUND(
    collection_rate_pct -
    LAG(collection_rate_pct) OVER (ORDER BY month), 1
  )                                                AS mom_change
FROM monthly_collection
ORDER BY month;
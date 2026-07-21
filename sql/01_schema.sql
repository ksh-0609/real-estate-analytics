-- ============================================
-- REAL ESTATE PORTFOLIO ANALYTICS SCHEMA
-- Mirrors Yardi Voyager data structure concepts
-- ============================================

CREATE DATABASE IF NOT EXISTS property_analytics;
USE property_analytics;

-- Table 1: Properties (the buildings)
CREATE TABLE IF NOT EXISTS properties (
  property_id    INT PRIMARY KEY,
  property_name  VARCHAR(100),
  city           VARCHAR(50),
  locality       VARCHAR(100),
  property_type  VARCHAR(30),
  total_units    INT,
  build_year     INT
);

-- Table 2: Units (individual apartments)
CREATE TABLE IF NOT EXISTS units (
  unit_id        INT PRIMARY KEY,
  property_id    INT,
  unit_number    VARCHAR(10),
  bhk_type       VARCHAR(10),
  area_sqft      INT,
  market_rent    DECIMAL(10,2),
  status         VARCHAR(20)
);

-- Table 3: Tenants
CREATE TABLE IF NOT EXISTS tenants (
  tenant_id      INT PRIMARY KEY,
  name           VARCHAR(100),
  email          VARCHAR(100),
  phone          VARCHAR(20),
  join_date      DATE
);

-- Table 4: Leases
CREATE TABLE IF NOT EXISTS leases (
  lease_id       INT PRIMARY KEY,
  unit_id        INT,
  tenant_id      INT,
  start_date     DATE,
  end_date       DATE,
  monthly_rent   DECIMAL(10,2),
  security_dep   DECIMAL(10,2),
  status         VARCHAR(20),
  renewed        TINYINT(1)
);

-- Table 5: Rent payments
CREATE TABLE IF NOT EXISTS rent_payments (
  payment_id     INT PRIMARY KEY,
  lease_id       INT,
  due_date       DATE,
  paid_date      DATE,
  amount_due     DECIMAL(10,2),
  amount_paid    DECIMAL(10,2),
  days_late      INT
);

-- Table 6: Maintenance tickets
CREATE TABLE IF NOT EXISTS maintenance (
  ticket_id      INT PRIMARY KEY,
  unit_id        INT,
  category       VARCHAR(50),
  raised_date    DATE,
  resolved_date  DATE,
  cost           DECIMAL(10,2),
  status         VARCHAR(20),
  priority       VARCHAR(10)
);
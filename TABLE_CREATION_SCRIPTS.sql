-- ============================================================
-- TABLE CREATION SCRIPTS FOR TELCO PROJECT
-- Oracle 23ai Free Edition
-- ============================================================

-- ============================================================
-- 1. TARIFFS TABLE
-- This table stores the available tariff plans offered by the
-- telecom company. Each tariff has its own data, minute, and
-- SMS limits along with a monthly fee. The TARIFF_ID serves
-- as the primary key and is referenced by the CUSTOMERS table.
-- ============================================================

CREATE TABLE TARIFFS (
    TARIFF_ID    NUMBER(10)     PRIMARY KEY,
    NAME         VARCHAR2(100)  NOT NULL,
    MONTHLY_FEE  NUMBER(10, 2)  NOT NULL,
    DATA_LIMIT   NUMBER(10)     NOT NULL,
    MINUTE_LIMIT NUMBER(10)     NOT NULL,
    SMS_LIMIT    NUMBER(10)     NOT NULL
);

-- ============================================================
-- 2. CUSTOMERS TABLE
-- This table stores all customer records. Each customer has a
-- unique CUSTOMER_ID, a name, a city of residence, the date
-- they signed up, and a reference to their subscribed tariff.
-- A foreign key constraint links TARIFF_ID to the TARIFFS table.
-- Indexes are created on CITY and SIGNUP_DATE to accelerate
-- queries that filter or group by these commonly-used columns.
-- ============================================================

CREATE TABLE CUSTOMERS (
    CUSTOMER_ID  NUMBER(10)     PRIMARY KEY,
    NAME         VARCHAR2(100)  NOT NULL,
    CITY         VARCHAR2(100)  NOT NULL,
    SIGNUP_DATE  DATE           NOT NULL,
    TARIFF_ID    NUMBER(10)     NOT NULL,
    CONSTRAINT fk_customer_tariff FOREIGN KEY (TARIFF_ID)
        REFERENCES TARIFFS (TARIFF_ID)
);

CREATE INDEX idx_customers_city ON CUSTOMERS (CITY);
CREATE INDEX idx_customers_signup_date ON CUSTOMERS (SIGNUP_DATE);
CREATE INDEX idx_customers_tariff_id ON CUSTOMERS (TARIFF_ID);

-- ============================================================
-- 3. MONTHLY_STATS TABLE
-- This table stores the monthly usage statistics for customers.
-- Each row represents one customer's usage for the current month,
-- including data consumption (in MB), minutes used, SMS sent,
-- and their payment status (PAID, LATE, or UNPAID). The ID
-- column is the primary key. CUSTOMER_ID references the
-- CUSTOMERS table via a foreign key constraint. Note: Due to
-- an insertion error, approximately 50 customers are missing
-- from this table (as described in Functional Requirement 4).
-- ============================================================

CREATE TABLE MONTHLY_STATS (
    ID              NUMBER(10)     PRIMARY KEY,
    CUSTOMER_ID     NUMBER(10)     NOT NULL,
    DATA_USAGE      NUMBER(10, 2)  DEFAULT 0,
    MINUTE_USAGE    NUMBER(10)     DEFAULT 0,
    SMS_USAGE       NUMBER(10)     DEFAULT 0,
    PAYMENT_STATUS  VARCHAR2(20)   NOT NULL,
    CONSTRAINT fk_monthly_customer FOREIGN KEY (CUSTOMER_ID)
        REFERENCES CUSTOMERS (CUSTOMER_ID)
);

CREATE INDEX idx_monthly_customer_id ON MONTHLY_STATS (CUSTOMER_ID);
CREATE INDEX idx_monthly_payment_status ON MONTHLY_STATS (PAYMENT_STATUS);

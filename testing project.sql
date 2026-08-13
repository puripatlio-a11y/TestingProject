-- Databricks notebook source
-- ==========================================
-- 1. BRONZE LAYER: 
-- ==========================================
CREATE OR REPLACE TABLE bronze_housing AS
SELECT 
    price,
    area,
    bedrooms,
    bathrooms,
    stories,
    mainroad,
    guestroom,
    basement,
    hotwaterheating,
    airconditioning,
    parking,
    prefarea,
    furnishingstatus,
    current_timestamp() AS ingested_at
FROM read_files(
    '/Volumes/workspace/default/housingsell/',
    format => 'csv',
    header => true,
    inferSchema => true
);

-- Check Bronze Data
SELECT * FROM bronze_housing LIMIT 5;


-- ==========================================
-- 2. SILVER LAYER: Data Cleaning & Feature Engineering
-- ==========================================
CREATE OR REPLACE TABLE silver_housing AS
SELECT
    CAST(price AS DOUBLE) AS price,
    CAST(area AS DOUBLE) AS area_sqft,
    ROUND(CAST(price AS DOUBLE) / CAST(area AS DOUBLE), 2) AS price_per_sqft,
    CAST(bedrooms AS INT) AS bedrooms,
    CAST(bathrooms AS INT) AS bathrooms,
    CAST(stories AS INT) AS stories,
    CAST(parking AS INT) AS parking,
    CASE WHEN LOWER(mainroad) = 'yes' THEN 1 ELSE 0 END AS is_mainroad,
    CASE WHEN LOWER(airconditioning) = 'yes' THEN 1 ELSE 0 END AS is_airconditioned,
    CASE WHEN LOWER(prefarea) = 'yes' THEN 1 ELSE 0 END AS is_prefarea,
    furnishingstatus,
    ingested_at
FROM bronze_housing;

-- Check Silver Data
SELECT * FROM silver_housing LIMIT 5;


-- ==========================================
-- 3. GOLD LAYER: Business Aggregation 
-- ==========================================
CREATE OR REPLACE TABLE gold_housing_summary AS
SELECT
    is_prefarea,
    furnishingstatus,
    COUNT(*) AS total_houses,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(price_per_sqft), 2) AS avg_price_per_sqft,
    ROUND(AVG(bedrooms), 1) AS avg_bedrooms
FROM silver_housing
GROUP BY is_prefarea, furnishingstatus
ORDER BY is_prefarea DESC, avg_price DESC;

-- แสดงผลลัพธ์ Gold Table
SELECT * FROM gold_housing_summary;
-- =====================================================================
-- Food Rescue and Redistribution Management System (Group 11)
-- Phase 6: Basic verification of table creation and sample data
-- Run after 01_ddl.sql and 02_sample_data.sql.
-- =====================================================================
USE food_rescue;

-- 1. Confirm that the 14 Phase 6 tables exist.
SHOW TABLES;

-- 2. Check the number of inserted records in each table.
SELECT 'System_User' AS table_name, COUNT(*) AS total_rows FROM `System_User`;
SELECT 'Organization' AS table_name, COUNT(*) AS total_rows FROM Organization;
SELECT 'Food_Category' AS table_name, COUNT(*) AS total_rows FROM Food_Category;
SELECT 'Donation' AS table_name, COUNT(*) AS total_rows FROM Donation;
SELECT 'Donation_Item' AS table_name, COUNT(*) AS total_rows FROM Donation_Item;
SELECT 'Inspection' AS table_name, COUNT(*) AS total_rows FROM Inspection;
SELECT 'Claim' AS table_name, COUNT(*) AS total_rows FROM Claim;
SELECT 'Claim_Item' AS table_name, COUNT(*) AS total_rows FROM Claim_Item;
SELECT 'Volunteer' AS table_name, COUNT(*) AS total_rows FROM Volunteer;
SELECT 'Vehicle' AS table_name, COUNT(*) AS total_rows FROM Vehicle;
SELECT 'Pickup' AS table_name, COUNT(*) AS total_rows FROM Pickup;
SELECT 'Delivery' AS table_name, COUNT(*) AS total_rows FROM Delivery;
SELECT 'Distribution' AS table_name, COUNT(*) AS total_rows FROM Distribution;
SELECT 'Audit_Log' AS table_name, COUNT(*) AS total_rows FROM Audit_Log;

-- 3. Check the required large sample table (expected: at least 500 rows).
SELECT COUNT(*) AS donation_item_rows FROM Donation_Item;

-- 4. Inspect a few records from the main tables.
SELECT * FROM Organization LIMIT 5;
SELECT * FROM Donation LIMIT 5;
SELECT * FROM Donation_Item LIMIT 5;
SELECT * FROM Claim LIMIT 5;
SELECT * FROM Claim_Item LIMIT 5;

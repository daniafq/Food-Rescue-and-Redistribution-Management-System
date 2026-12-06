USE food_rescue;
SHOW TABLES;
SELECT 'System_User' AS table_name, COUNT(*) AS total_rows FROM `System_User`
UNION ALL SELECT 'Organization', COUNT(*) FROM Organization
UNION ALL SELECT 'Food_Category', COUNT(*) FROM Food_Category
UNION ALL SELECT 'Donation', COUNT(*) FROM Donation
UNION ALL SELECT 'Donation_Item', COUNT(*) FROM Donation_Item
UNION ALL SELECT 'Inspection', COUNT(*) FROM Inspection
UNION ALL SELECT 'Claim', COUNT(*) FROM Claim
UNION ALL SELECT 'Claim_Item', COUNT(*) FROM Claim_Item
UNION ALL SELECT 'Volunteer', COUNT(*) FROM Volunteer
UNION ALL SELECT 'Vehicle', COUNT(*) FROM Vehicle
UNION ALL SELECT 'Pickup', COUNT(*) FROM Pickup
UNION ALL SELECT 'Delivery', COUNT(*) FROM Delivery
UNION ALL SELECT 'Distribution', COUNT(*) FROM Distribution
UNION ALL SELECT 'Audit_Log', COUNT(*) FROM Audit_Log;

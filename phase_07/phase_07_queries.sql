-- =====================================================================
-- FOOD RESCUE AND REDISTRIBUTION MANAGEMENT SYSTEM | GROUP 11
-- SIMPLIFIED PHASE 7: QUERY CODE ONLY
-- MySQL 8.0+
-- No triggers, views, indexes, CTEs, or window functions.
-- Run after Phase 6 DDL and sample-data scripts.
-- =====================================================================

USE food_rescue;

-- ---------------------------------------------------------------------
-- A. MULTI-TABLE JOIN QUERIES (Q1-Q5)
-- ---------------------------------------------------------------------

-- Q1. Donations posted by approved donor organizations.
SELECT d.donation_id, o.name AS donor_name, o.city, d.posted_at
FROM Donation d
JOIN Organization o ON o.org_id = d.donor_org_id
WHERE o.org_type = 'Donor' AND o.approval_status = 'Approved'
ORDER BY d.posted_at DESC;

-- Q2. Available food items with category and donor information.
SELECT i.item_id, i.item_name, fc.name AS category,
       i.quantity, i.unit, i.expiry_datetime, o.name AS donor_name
FROM Donation_Item i
JOIN Food_Category fc ON fc.category_id = i.category_id
JOIN Donation d ON d.donation_id = i.donation_id
JOIN Organization o ON o.org_id = d.donor_org_id
WHERE i.status = 'Available'
ORDER BY i.expiry_datetime;

-- Q3. Claims made by NGOs and shelters.
SELECT c.claim_id, o.name AS recipient_name, o.org_type,
       c.claimed_at, c.status
FROM Claim c
JOIN Organization o ON o.org_id = c.recipient_org_id
WHERE o.org_type IN ('NGO', 'Shelter')
ORDER BY c.claimed_at DESC;

-- Q4. Pickup and delivery progress for each claim.
SELECT p.pickup_id, p.claim_id, p.status AS pickup_status,
       v.full_name AS pickup_volunteer,
       de.delivery_id, de.status AS delivery_status,
       dv.full_name AS delivery_volunteer
FROM Pickup p
LEFT JOIN Volunteer v ON v.volunteer_id = p.volunteer_id
LEFT JOIN Delivery de ON de.pickup_id = p.pickup_id
LEFT JOIN Volunteer dv ON dv.volunteer_id = de.volunteer_id
ORDER BY p.pickup_id;

-- Q5. Inspected items that have been claimed.
SELECT ci.claim_id, i.item_id, i.item_name,
       ins.approved_qty, ci.claimed_qty, ci.status AS claim_item_status
FROM Claim_Item ci
JOIN Donation_Item i ON i.item_id = ci.item_id
JOIN Inspection ins ON ins.item_id = i.item_id
JOIN Claim c ON c.claim_id = ci.claim_id
ORDER BY ci.claim_id, i.item_id;


-- ---------------------------------------------------------------------
-- B. GROUP BY AND HAVING QUERIES (Q6-Q8)
-- ---------------------------------------------------------------------

-- Q6. Donors who have posted at least five donations.
SELECT o.org_id, o.name, COUNT(d.donation_id) AS donation_count
FROM Organization o
JOIN Donation d ON d.donor_org_id = o.org_id
WHERE o.org_type = 'Donor'
GROUP BY o.org_id, o.name
HAVING COUNT(d.donation_id) >= 5
ORDER BY donation_count DESC;

-- Q7. Food categories containing at least ten donated items.
SELECT fc.category_id, fc.name, COUNT(i.item_id) AS item_count
FROM Food_Category fc
JOIN Donation_Item i ON i.category_id = fc.category_id
GROUP BY fc.category_id, fc.name
HAVING COUNT(i.item_id) >= 10
ORDER BY item_count DESC;

-- Q8. Recipient organizations with more than 100 total units claimed.
SELECT o.org_id, o.name, SUM(ci.claimed_qty) AS total_claimed
FROM Organization o
JOIN Claim c ON c.recipient_org_id = o.org_id
JOIN Claim_Item ci ON ci.claim_id = c.claim_id
GROUP BY o.org_id, o.name
HAVING SUM(ci.claimed_qty) > 100
ORDER BY total_claimed DESC;


-- ---------------------------------------------------------------------
-- C. SUBQUERIES (Q9-Q11)
-- ---------------------------------------------------------------------

-- Q9. Items whose quantity is greater than the average item quantity.
SELECT item_id, item_name, quantity, unit
FROM Donation_Item
WHERE quantity > (SELECT AVG(quantity) FROM Donation_Item)
ORDER BY quantity DESC;

-- Q10. Organizations that have never posted a donation.
SELECT org_id, name, org_type
FROM Organization
WHERE org_id NOT IN (
    SELECT donor_org_id FROM Donation
)
ORDER BY name;

-- Q11. Items whose approved inspection quantity is above the overall
-- average approved inspection quantity.
SELECT i.item_id, i.item_name, ins.approved_qty
FROM Donation_Item i
JOIN Inspection ins ON ins.item_id = i.item_id
WHERE ins.approved_qty > (
    SELECT AVG(ins2.approved_qty)
    FROM Inspection ins2
)
ORDER BY ins.approved_qty DESC;


-- ---------------------------------------------------------------------
-- D. SIMPLE AGGREGATION QUERIES (Q12-Q13)
-- Replaces CTE and window-function examples with ordinary SQL.
-- ---------------------------------------------------------------------

-- Q12. Number of donations made by each donor organization.
SELECT o.org_id, o.name,
       COUNT(d.donation_id) AS donation_count
FROM Organization o
LEFT JOIN Donation d ON d.donor_org_id = o.org_id
WHERE o.org_type = 'Donor'
GROUP BY o.org_id, o.name
ORDER BY donation_count DESC, o.name;

-- Q13. Total claimed quantity for each claim.
SELECT c.claim_id, c.status,
       COALESCE(SUM(ci.claimed_qty), 0) AS total_claimed_quantity
FROM Claim c
LEFT JOIN Claim_Item ci ON ci.claim_id = c.claim_id
GROUP BY c.claim_id, c.status
ORDER BY total_claimed_quantity DESC;


-- ---------------------------------------------------------------------
-- E. SET OPERATION QUERIES (Q14-Q15)
-- ---------------------------------------------------------------------

-- Q14. People registered as system users or volunteers.
SELECT full_name AS person_name, 'System User' AS person_type
FROM `System_User`
UNION
SELECT full_name AS person_name, 'Volunteer' AS person_type
FROM Volunteer
ORDER BY person_name;

-- Q15. Approved donors, NGOs and shelters.
SELECT org_id, name, org_type
FROM Organization
WHERE approval_status = 'Approved'
  AND org_type IN ('Donor', 'NGO', 'Shelter')
ORDER BY name;


-- ---------------------------------------------------------------------
-- F. ADDITIONAL FOOD RESCUE DOMAIN QUERIES (Q16-Q20)
-- ---------------------------------------------------------------------

-- Q16. Food items expiring within the next 24 hours.
SELECT item_id, item_name, quantity, unit, expiry_datetime
FROM Donation_Item
WHERE expiry_datetime BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL 1 DAY)
  AND status NOT IN ('Expired', 'Rejected', 'Cancelled')
ORDER BY expiry_datetime;

-- Q17. Total approved and rejected quantities from inspections.
SELECT SUM(approved_qty) AS total_approved,
       SUM(rejected_qty) AS total_rejected
FROM Inspection;

-- Q18. Volunteers who have completed at least one pickup.
SELECT DISTINCT v.volunteer_id, v.full_name, v.phone
FROM Volunteer v
JOIN Pickup p ON p.volunteer_id = v.volunteer_id
WHERE p.status = 'Completed'
ORDER BY v.full_name;

-- Q19. Failed deliveries requiring follow-up.
SELECT delivery_id, pickup_id, volunteer_id, status,
       fail_reason, retry_count
FROM Delivery
WHERE status = 'Failed'
ORDER BY retry_count DESC, delivery_id;

-- Q20. Claimed, collected and received quantity for each claim item.
SELECT ci.claim_id, ci.item_id, i.item_name,
       ci.claimed_qty, ci.collected_qty, ci.received_qty,
       (ci.claimed_qty - COALESCE(ci.received_qty, 0)) AS not_received_qty
FROM Claim_Item ci
JOIN Donation_Item i ON i.item_id = ci.item_id
ORDER BY ci.claim_id, ci.item_id;

-- END OF SIMPLIFIED QUERY CODE

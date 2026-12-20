# Data Dictionary

Phase 6, aligned with Phases 2, 3 and 5. Rules that depend on other rows, the current time or the user's role (BR-01, BR-03 to BR-07, BR-09, BR-10, BR-11, BR-13, BR-15) are enforced by stored procedures; the constraints below cover the rest.

**Food Rescue and Redistribution Management System** (Group 11, MySQL database `food_rescue`)

## 1. System_User

Staff members who administer the system or inspect food.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| user_id | INT | Unique staff identifier | PK, AUTO_INCREMENT |
| full_name | VARCHAR(100) | Staff member's full name | NOT NULL |
| email | VARCHAR(100) | Login and contact email | NOT NULL, UNIQUE |
| role | VARCHAR(10) | Admin or Inspector | NOT NULL, CHECK IN ('Admin','Inspector') |
| is_active | BOOLEAN | Whether the account is in use | NOT NULL, DEFAULT 1 |

## 2. Organization

Donors, NGOs and shelters in one table, separated by org_type.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| org_id | INT | Unique organization identifier | PK, AUTO_INCREMENT |
| name | VARCHAR(100) | Organization name | NOT NULL |
| org_type | VARCHAR(10) | Donor, NGO or Shelter | NOT NULL, CHECK IN ('Donor','NGO','Shelter') |
| donor_kind | VARCHAR(15) | Kind of donor; empty for NGOs and shelters | NULL, CHECK IN ('Restaurant','Bakery','Grocery'); required for Donor, NULL otherwise (chk_donor_kind) |
| street | VARCHAR(150) | Street part of the address | NOT NULL |
| city | VARCHAR(50) | City part of the address | NOT NULL |
| phone | VARCHAR(20) | Contact number | NOT NULL, UNIQUE |
| email | VARCHAR(100) | Contact email | NOT NULL, UNIQUE |
| approval_status | VARCHAR(10) | Result of the administrator's review | NOT NULL, DEFAULT 'Pending', CHECK IN ('Pending','Approved','Rejected') |
| approved_by | INT | Administrator who reviewed the organization; empty until reviewed | NULL, FK to System_User(user_id), ON DELETE SET NULL |
| registered_on | DATETIME | When the organization registered | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

## 3. Food_Category

Types of food; categories form a hierarchy.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| category_id | INT | Unique category identifier | PK, AUTO_INCREMENT |
| name | VARCHAR(50) | Category name | NOT NULL, UNIQUE |
| parent_category_id | INT | Parent category; empty for top-level categories | NULL, FK to Food_Category(category_id), ON DELETE RESTRICT |

## 4. Donation

One posting made by a donor; its food is held in Donation_Item.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| donation_id | INT | Unique donation identifier | PK, AUTO_INCREMENT |
| donor_org_id | INT | Donor that posted the donation | NOT NULL, FK to Organization(org_id), ON DELETE RESTRICT |
| posted_at | DATETIME | When the donation was posted | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

## 5. Donation_Item

One food item inside a donation (weak entity).

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| item_id | INT | Unique item identifier (surrogate key) | PK, AUTO_INCREMENT |
| donation_id | INT | Donation the item belongs to | NOT NULL, FK to Donation(donation_id) ON DELETE CASCADE, UNIQUE with line_no |
| line_no | TINYINT | Item number inside the donation (partial key) | NOT NULL, UNIQUE with donation_id |
| category_id | INT | Food category of the item | NOT NULL, FK to Food_Category(category_id), ON DELETE RESTRICT |
| item_name | VARCHAR(100) | Name of the food, e.g. Chicken biryani | NOT NULL |
| quantity | DECIMAL(8,2) | Posted quantity | NOT NULL, CHECK > 0 |
| unit | VARCHAR(10) | Unit of the quantity | NOT NULL, CHECK IN ('kg','litre','pack','piece') |
| expiry_datetime | DATETIME | Time after which the food is unsafe | NOT NULL |
| status | VARCHAR(15) | Current state of the item | NOT NULL, DEFAULT 'Available', CHECK IN ('Available','Inspected','Claimed','Expired','Rejected','Cancelled') |

## 6. Inspection

Recorded quality check of one item (at most one per item).

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| inspection_id | INT | Unique inspection identifier | PK, AUTO_INCREMENT |
| item_id | INT | Item that was inspected | NOT NULL, UNIQUE, FK to Donation_Item(item_id) ON DELETE CASCADE |
| inspector_id | INT | Inspector who did the check | NOT NULL, FK to System_User(user_id), ON DELETE RESTRICT |
| inspected_at | DATETIME | Date and time of the inspection | NOT NULL |
| approved_qty | DECIMAL(8,2) | Quantity passed as safe | NOT NULL, CHECK >= 0 |
| rejected_qty | DECIMAL(8,2) | Quantity rejected | NOT NULL, CHECK >= 0 |
| reject_reason | VARCHAR(200) | Why food was rejected | NULL; required when rejected_qty > 0 (chk_reject_reason) |

## 7. Claim

A request by an NGO or shelter for food.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| claim_id | INT | Unique claim identifier | PK, AUTO_INCREMENT |
| recipient_org_id | INT | NGO or shelter making the claim | NOT NULL, FK to Organization(org_id), ON DELETE RESTRICT |
| claimed_at | DATETIME | When the claim was made | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| status | VARCHAR(15) | State of the claim | NOT NULL, CHECK IN ('Accepted','Declined','Cancelled','Completed') |

## 8. Claim_Item

Quantity of one item in one claim (resolves the M:N between Claim and Donation_Item).

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| claim_id | INT | Claim the line belongs to | PK (part), FK to Claim(claim_id) ON DELETE CASCADE |
| item_id | INT | Item that is claimed | PK (part), FK to Donation_Item(item_id) ON DELETE RESTRICT |
| claimed_qty | DECIMAL(8,2) | Quantity requested | NOT NULL, CHECK > 0 |
| collected_qty | DECIMAL(8,2) | Quantity actually collected at pickup | NULL; must not exceed claimed_qty (chk_collected) |
| received_qty | DECIMAL(8,2) | Quantity the recipient confirmed receiving | NULL; must not exceed collected_qty (chk_received) |
| status | VARCHAR(15) | Progress of this line | NOT NULL, DEFAULT 'Claimed', CHECK IN ('Claimed','Picked Up','Delivered','Distributed','Failed') |

## 9. Volunteer

A person who performs pickups and deliveries.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| volunteer_id | INT | Unique volunteer identifier | PK, AUTO_INCREMENT |
| full_name | VARCHAR(100) | Volunteer's full name | NOT NULL |
| phone | VARCHAR(20) | Contact number | NOT NULL, UNIQUE |
| availability_status | VARCHAR(15) | Whether the volunteer can take tasks | NOT NULL, DEFAULT 'Available', CHECK IN ('Available','Busy','Unavailable') |

## 10. Vehicle

A vehicle used for pickups and deliveries.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| vehicle_id | INT | Unique vehicle identifier | PK, AUTO_INCREMENT |
| plate_no | VARCHAR(15) | Registration number | NOT NULL, UNIQUE |
| vehicle_type | VARCHAR(30) | Bike, Van or Pickup Truck | NOT NULL |
| is_available | BOOLEAN | Whether the vehicle can be used | NOT NULL, DEFAULT 1 |

## 11. Pickup

One attempt to collect the food of a claim from the donor.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| pickup_id | INT | Unique pickup identifier | PK, AUTO_INCREMENT |
| claim_id | INT | Claim being collected | NOT NULL, FK to Claim(claim_id), ON DELETE RESTRICT |
| volunteer_id | INT | Assigned volunteer; empty while pending | NULL, FK to Volunteer(volunteer_id), ON DELETE SET NULL |
| vehicle_id | INT | Vehicle used; optional | NULL, FK to Vehicle(vehicle_id), ON DELETE SET NULL |
| assigned_at | DATETIME | When the pickup was assigned | NULL |
| picked_at | DATETIME | When the food was collected | NULL |
| status | VARCHAR(10) | Pickup state | NOT NULL, DEFAULT 'Pending', CHECK IN ('Pending','Completed','Failed') |
| fail_reason | VARCHAR(200) | Why the attempt failed | NULL; required when status is Failed (chk_pickup_fail) |

## 12. Delivery

Delivery of collected food to the recipient (at most one per pickup).

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| delivery_id | INT | Unique delivery identifier | PK, AUTO_INCREMENT |
| pickup_id | INT | Pickup that this delivery follows | NOT NULL, UNIQUE, FK to Pickup(pickup_id), ON DELETE RESTRICT |
| volunteer_id | INT | Volunteer who delivers | NOT NULL, FK to Volunteer(volunteer_id), ON DELETE RESTRICT |
| vehicle_id | INT | Vehicle used; optional | NULL, FK to Vehicle(vehicle_id), ON DELETE SET NULL |
| delivered_at | DATETIME | When the food was delivered | NULL |
| status | VARCHAR(10) | Delivery state | NOT NULL, DEFAULT 'Pending', CHECK IN ('Pending','Delivered','Failed') |
| fail_reason | VARCHAR(200) | Why the delivery failed | NULL; required when status is Failed (chk_delivery_fail) |
| retry_count | INT | Number of retries made | NOT NULL, DEFAULT 0, CHECK >= 0 |

## 13. Distribution

Final record confirming what the recipient received (at most one per delivery).

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| distribution_id | INT | Unique distribution identifier | PK, AUTO_INCREMENT |
| delivery_id | INT | Delivery being confirmed | NOT NULL, UNIQUE, FK to Delivery(delivery_id), ON DELETE RESTRICT |
| received_at | DATETIME | When the recipient received the food | NOT NULL |
| received_by | VARCHAR(100) | Name of the person who received it | NOT NULL |
| remarks | VARCHAR(200) | Notes, e.g. shortage noted | NULL |

## 14. Audit_Log

History of changes to statuses and finalized records; written by the stored procedures in the same transaction as the change; no foreign keys so history survives deletions.

| Column | Type | Meaning | Constraints |
|---|---|---|---|
| log_id | BIGINT | Unique log identifier | PK, AUTO_INCREMENT |
| table_name | VARCHAR(30) | Table that changed | NOT NULL |
| record_id | INT | Key of the changed row | NOT NULL |
| action | VARCHAR(10) | Type of change | NOT NULL, CHECK IN ('INSERT','UPDATE','DELETE') |
| old_value | TEXT | Value before the change | NULL |
| new_value | TEXT | Value after the change | NULL |
| changed_by | VARCHAR(100) | Database user who made the change | NULL |
| changed_at | DATETIME | When the change was made | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

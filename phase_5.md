**DATABASE SYSTEMS SEMESTER PROJECT**

**Food Rescue and Redistribution**
**Management System**

**PHASE 5: RELATIONAL SCHEMA AND NORMALIZATION**

| **Project detail** | **Information** |
| --- | --- |
| Group | Group 11 |
| Member 1 | Dania Farooq (bcsf25m046) |
| Member 2 | Minahil Nadeem (bcsf25m048) |
| GitHub repository | https://github.com/daniafq/Food-Rescue-and-Redistribution-Management-System |
| DBMS | MySQL |

**1. Scope and Design Conventions**

The tables and relationships in this section are based on the entities and business rules described in Phases 2 and 3 in MySQL

Generated IDs use INT AUTO_INCREMENT or BIGINT AUTO_INCREMENT, depending on requirements.The design uses data types such as VARCHAR, DECIMAL, DATETIME, BOOLEAN and TEXT, as proposed in Phase 3.

**Info about k****e****ys:**

 PK means Primary Key, FK means Foreign Key, and UQ means a UNIQUE constraint.

A foreign key that allows NULL represents an optional relationship. If the foreign key is NOT NULL, the relationship is mandatory.

CHECK constraints are suitable for straightforward rules, such as valid quantities or allowed values. Rules that depend on multiple rows or on a user's role will need triggers or transaction-level checks, as described in Phases 2 and 3.

One important design choice concerns Donation_Item. It keeps item_id as its primary key, as shown in Phase 3, and also applies UNIQUE(donation_id, line_no). This keeps the donation and line number combination unique while making it easier for other tables to refer to an item through one foreign key.

The entity name System_User is kept from Phase 3. If the MySQL environment requires it, the table name can be written with backticks as `System_User`.

**2. ERD-to-Relational Mapping**

| **Mapping step** | **Rule applied** | **Application****.** |
| --- | --- | --- |
| 1. Strong entities | Create one relation for each strong entity. Copy its simple attributes; select its identifier as PK. | Organization, System_User, Food_Category, Donation, Inspection, Claim, Volunteer, Vehicle, Pickup, Delivery, Distribution, Audit_Log. |
| 2. Composite attribute | Replace a composite attribute with its component attributes. | Organization.address becomes street and city; no separate address column is stored. |
| 3. 1:N relationship | Place the PK of the one-side as an FK in the many-side relation. | Organization.approved_by → System_User.user_id; Donation.donor_org_id → Organization.org_id; Donation_Item.category_id → Food_Category.category_id; and the other 1:N relationships listed below. |
| 4. Recursive 1:N relationship | Place a nullable self-referencing FK in the same relation. | Food_Category.parent_category_id → Food_Category.category_id. |
| 5. Weak entity | Create a relation for the weak entity and include the owner key. Preserve its partial key; use the agreed identifier strategy. | Donation_Item has item_id as PK and UNIQUE(donation_id, line_no); donation_id is an FK to Donation. |
| 6. 1:1 relationship | Place an FK on the dependent/total-participation side and make it UNIQUE. | Inspection.item_id is UNIQUE; Delivery.pickup_id is UNIQUE; Distribution.delivery_id is UNIQUE. |
| 7. M:N relationship | Create an associative relation. Include the PKs of both participating relations as a composite PK, plus relationship attributes. | Claim_Item(claim_id, item_id, claimed_qty, collected_qty, received_qty, status). |
| 8. Optional participation | Allow NULL in the FK where the relationship is optional; otherwise require a value. | Organization.approved_by, Pickup.volunteer_id and Pickup.vehicle_id may be NULL while pending/unassigned. |
| 9. Derived attributes | Do not store values that can be calculated from base data. | time_remaining, is_urgent, remaining_qty, inspection result, donation overall status and shortfall are calculated in queries/views. |

**3. Complete Relational Schema**

The schema marks primary keys, foreign keys and unique constraints explicitly. Attributes are treated as NOT NULL unless they are marked NULL oroptional.

**3.1 Organization**

**Organization(****org_id**** PK, name, ****org_type****, ****donor_kind**** NULL, street, city, phone UQ, email UQ NULL, ****approval_status****, ****approved_by**** FK NULL, ****registered_on****)**

Constraints / notes: CHECK org_type IN ('Donor','NGO','Shelter'); donor_kind is nullable for non-donors and, when present, is Restaurant/Bakery/Grocery; approval_status is Pending/Approved/Rejected.

**3.2 ****System_User**

**System_****User****(****user_id**** PK, ****full_name****, email UQ, role, ****is_active****)**

Constraints : CHECK role IN ('Admin' ,'Inspector'); is_active is Boolean.

**3.3 ****Food_Category**

**Food_****Category****(****category_id**** PK, name UQ, ****parent_category_id**** FK NULL)**

Constraints : parent_category_id references Food_Category.category_id; NULL identifies a top-line category.

**3.4 Donation**

**Donation(****donation_id**** PK, ****donor_org_id**** FK, ****posted_at****)**

Constraints : donor_org_id references Organization.org_id; a trigger that ensures the organization is an approved Donor.

**3.5 ****Donation_Item**

**Donation_****Item****(****item_id**** PK, ****donation_id**** FK, ****line_no****, ****category_id**** FK, ****item_name****, quantity, unit, ****expiry_datetime****, status, ****UQ(****donation_id****, ****line_no****))**

Constraints : quantity > 0; unit IN ('kg','litre','pack','piece'); status IN ('Available','Inspected','Claimed','Expired','Rejected','Cancelled'). Expiry must be after posting time, enforced with a trigger.

**3.6 Inspection**

**Inspection(****inspection_id**** PK, ****item_id**** FK UQ, ****inspector_id**** FK, ****inspected_at****, ****approved_qty****, ****rejected_qty****, ****reject_reason**** NULL)**

Constraints: item_id is UNIQUE to enforce at most one inspection per item. approved_qty and rejected_qty >= 0; a reason is required when rejected_qty > 0; trigger checks their total against posted quantity.

**3.7 Claim**

**Claim(****claim_id**** PK, ****recipient_org_id**** FK, ****claimed_at****, status)**

Constraints : recipient_org_id references Organization.org_id; trigger ensures an approved NGO or Shelter. status IN ('Accepted','Declined','Cancelled','Completed').

**3.8 ****Claim_Item**

**Claim_****Item****(****claim_id**** PK/FK, ****item_id**** PK/FK, ****claimed_qty****, ****collected_qty**** NULL, ****received_qty**** NULL, status)**

Constraints : Composite PK (claim_id,item_id). claimed_qty > 0; collected_qty <= claimed_quantitty when present; received_qty <= collected_qty when present. Trigger/transaction enforces approved remaining quantity and same-donation rule.

**3.9 Volunteer**

**Volunteer(****volunteer_id**** PK, ****full_name****, phone UQ, ****availability_status****)**

Constraints : availability_status IN ('Available ' ,'Busy' ,'Unavailable').

**3.10 Vehicle**

**Vehicle(****vehicle_id**** PK, ****plate_no**** UQ, ****vehicle_type****, ****is_available****)**

Constraints: is_available is Boolean.

**3.11 Pickup**

**Pickup(****pickup_id**** PK, ****claim_id**** FK, ****volunteer_id**** FK NULL, ****vehicle_id**** FK NULL, ****assigned_at**** NULL, ****picked_at**** NULL, status, ****fail_reason**** NULL)**

Constraints : status IN ('Pending','Completed','Failed'); fail_reason required when status='Failed'. Volunteer/vehicle can be NULL while pending.

**3.12 Delivery**

**Delivery(****delivery_id**** PK, ****pickup_id**** FK UQ, ****volunteer_id**** FK, ****vehicle_id**** FK NULL, ****delivered_at**** NULL, status, ****fail_reason**** NULL, ****retry_count****)**

Constraints: pickup_id UNIQUE gives at most one Delivery per Pickup. status IN ('Pending','Delivered','Failed'); fail_reason required when Failed; retry_count >= 0.

**3.13 Distribution**

**Distribution(****distribution_id**** PK, ****delivery_id**** FK UQ, ****received_at****, ****received_by****, remarks NULL)**

Constraints : delivery_id UNIQUE gives at most one Distribution per Delivery.

**3.14 ****Audit_Log**

**Audit_****Log****(****log_id**** PK, ****table_name****, ****record_id****, action, ****old_value**** NULL, ****new_value**** NULL, ****changed_by**** NULL, ****changed_at****)**

Constraints : No foreign keys intentionally. action IN ('INSERT','UPDATE','DELETE'). Keeps history even if the referenced application row is later deleted.

**4. Foreign Keys and Referential Actions**

The referential actions are chosen to protect important project records. CASCADE is used only for records that depend directly on another record. RESTRICT is used when deleting a parent record could break the donation, claim or delivery history. SET NULL is suitable for optional staff references, where the record should remain even if the staff reference is no longer available.

| **Foreign key** | **Referenced key** | **Action** | **Reason** |
| --- | --- | --- | --- |
| Organization.approved_by | System_User.user_id | SET NULL | If the approving staff account is deleted, retain the organization and clear the optional approver reference. |
| Food_Category.parent_category_id | Food_Category.category_id | RESTRICT | Prevent deletion of a parent category while child categories still refer to it; re-parent children first. |
| Donation.donor_org_id | Organization.org_id | RESTRICT | A donor with donation history must not be deleted and leave orphaned donations. |
| Donation_Item.donation_id | Donation.donation_id | CASCADE | Donation_Item is dependent on its Donation; deleting a donation removes its item rows. |
| Donation_Item.category_id | Food_Category.category_id | RESTRICT | A category used by food items cannot be deleted while referenced. |
| Inspection.item_id | Donation_Item.item_id | CASCADE | An inspection is dependent on the inspected item; item deletion removes its inspection. |
| Inspection.inspector_id | System_User.user_id | RESTRICT | Preserve inspector attribution for quality-control records. |
| Claim.recipient_org_id | Organization.org_id | RESTRICT | Preserve recipient and claim history. |
| Claim_Item.claim_id | Claim.claim_id | CASCADE | Claim lines are dependent on their parent claim. |
| Claim_Item.item_id | Donation_Item.item_id | RESTRICT | Do not delete an item that has claim history. |
| Pickup.claim_id | Claim.claim_id | RESTRICT | Preserve pickup attempts and their claim history. |
| Pickup.volunteer_id | Volunteer.volunteer_id | SET NULL | A volunteer may be removed while historical pickup details remain; assignment is optional. |
| Pickup.vehicle_id | Vehicle.vehicle_id | SET NULL | Preserve pickup history if an optional vehicle record is removed. |
| Delivery.pickup_id | Pickup.pickup_id | RESTRICT | A pickup referenced by a delivery must remain for traceability. |
| Delivery.volunteer_id | Volunteer.volunteer_id | RESTRICT | Preserve the identity of the volunteer responsible for delivery. |
| Delivery.vehicle_id | Vehicle.vehicle_id | SET NULL | Vehicle is optional for a delivery; preserve delivery if vehicle record is removed. |
| Distribution.delivery_id | Delivery.delivery_id | RESTRICT | Preserve delivery history behind a final receipt. |

Audit_Log does not use foreign keys. Instead, it stores the table name and record ID as ordinary values. This allows the audit entry to remain available even if the original application record is later changed or deleted, matching the Phase 3 design.

**5. Functional Dependencies**

A functional dependency, written as X → Y, means that each value of X is associated with exactly one value of Y. The dependencies listed below are based on the candidate keys and the meaning of each table.

| **Relation** | **Functional dependencies** |
| --- | --- |
| Organization | org_id → name, org_type, donor_kind, street, city, phone, email, approval_status, approved_by, registered_on. Also phone → org_id (unique); email → org_id for non-NULL email values. |
| System_User | user_id → full_name, email, role, is_active; email → user_id. |
| Food_Category | category_id → name, parent_category_id; name → category_id (unique). |
| Donation | donation_id → donor_org_id, posted_at. |
| Donation_Item | item_id → donation_id, line_no, category_id, item_name, quantity, unit, expiry_datetime, status; (donation_id, line_no) → item_id, category_id, item_name, quantity, unit, expiry_datetime, status. |
| Inspection | inspection_id → item_id, inspector_id, inspected_at, approved_qty, rejected_qty, reject_reason; item_id → inspection_id, inspector_id, inspected_at, approved_qty, rejected_qty, reject_reason (item_id is UNIQUE). |
| Claim | claim_id → recipient_org_id, claimed_at, status. |
| Claim_Item | (claim_id, item_id) → claimed_qty, collected_qty, received_qty, status. Neither claim_id nor item_id alone determines all non-key attributes. |
| Volunteer | volunteer_id → full_name, phone, availability_status; phone → volunteer_id (unique). |
| Vehicle | vehicle_id → plate_no, vehicle_type, is_available; plate_no → vehicle_id (unique). |
| Pickup | pickup_id → claim_id, volunteer_id, vehicle_id, assigned_at, picked_at, status, fail_reason. |
| Delivery | delivery_id → pickup_id, volunteer_id, vehicle_id, delivered_at, status, fail_reason, retry_count; pickup_id → delivery_id, volunteer_id, vehicle_id, delivered_at, status, fail_reason, retry_count (pickup_id is UNIQUE). |
| Distribution | distribution_id → delivery_id, received_at, received_by, remarks; delivery_id → distribution_id, received_at, received_by, remarks (delivery_id is UNIQUE). |
| Audit_Log | log_id → table_name, record_id, action, old_value, new_value, changed_by, changed_at. |

For nullable UNIQUE columns, MySQL allows more than one NULL value. Therefore, a dependency such as email → org_id applies when an email address is actually provided. The same point applies to other optional unique values.

The design does not assume that names identify records. For example, two food categories or volunteers could have the same name, so dependencies such as name → category_id or full_name → volunteer_id are not used.

**6. Normalization Proof**

**6.1 Example A: Donation posting data — UNF to 3NF**

Imagine a donation form that stores the donor's information together with a list of all the food items included in that donation. In an unnormalized design, the item list would appear as a repeating group:

**DONATION_****FORM(**donation_id, donor_org_id, donor_name, donor_phone, posted_at, {line_no, item_name, category_name, quantity, unit, expiry_datetime, status}

The braces show the repeating group. Since one donation can contain several food items, the item list is not a single atomic value. For this reason, the relation is not yet in First Normal Form (1NF).

**Step 1 — First Normal Form (1NF)**

To reach 1NF, place each donation item on its own row. Each field then contains one value, and the repeating group is removed. The pair (donation_id, line_no) identifies each item line. Some donation and donor details will repeat at this stage, but the values are now atomic.

DONATION_ITEM_1NF(donation_id, line_no, donor_org_id, donor_name, donor_phone, posted_at, item_name, category_name, quantity, unit, expiry_datetime, status

Candidate key: (donation_id, line_no).

**Step 2 — Second Normal Form (2NF)**

The 1NF table has a composite key: (donation_id, line_no). However, donor_org_id and posted_at describe the donation as a whole, so they depend only on donation_id. The food-item details depend on the complete composite key. This is a partial dependency, so the table is split into the following relations:

DONATION(donation_id PK, donor_org_id, posted_at)

DONATION_ITEM(donation_id PK/FK, line_no PK, item_name, category_name, quantity, unit, expiry_datetime, status)

After this split, the non-key attributes in each relation depend on that relation's full key.

**Step 3 — Third Normal Form (3NF)**

There are still attributes that describe other entities rather than the key of the current table. For example, category_name describes a food category, while donor_name and donor_phone describe the donor organization. These details should be stored in their own relations instead of being repeated in the donation and item tables:

ORGANIZATION(org_id PK, name, phone, ...)

DONATION(donation_id PK, donor_org_id FK, posted_at)

FOOD_CATEGORY(category_id PK, name, parent_category_id FK)

DONATION_ITEM(item_id PK, donation_id FK, line_no, category_id FK, item_name, quantity, unit, expiry_datetime, status, UNIQUE(donation_id,line_no))

In the final design, donor and category descriptions are not repeated in Donation_Item. Donor information can be reached through Donation and Organization, while category information is available through Donation_Item and Food_Category. The item table retains item_id as its primary key and the unique pair (donation_id, line_no), following Phase 3.

**6.2 Example B: Claim and collection data — UNF/1NF to 3NF**

A claim sheet could also be designed as one large table containing the claim, its items and the pickup information. If a claim includes several items, the claim and pickup details would be repeated on each item line. A simplified example is shown below:

CLAIM_SHEET(claim_id, recipient_org_id, recipient_name, claimed_at, status, item_id, item_name, category_name, claimed_qty, collected_qty, received_qty, pickup_id, volunteer_id, volunteer_name, vehicle_id, plate_no)

When a claim contains multiple items, details about the claim and pickup are repeated. This can cause update, insertion and deletion anomalies. For example, changing a recipient's details may require changes in several rows.

**Step 1 — First Normal Form (1NF)**

For 1NF, store each claimed item on a separate row and keep every field atomic. The pair (claim_id, item_id) identifies each claim line.

**Step 2 — Second Normal Form (2NF)**

The claim's recipient, date and status depend on claim_id alone. Details about the food item depend on item_id, while quantities and the line status describe the relationship between a particular claim and item. To remove these partial dependencies, separate the information into:

CLAIM(claim_id PK, recipient_org_id FK, claimed_at, status)

CLAIM_ITEM(claim_id PK/FK, item_id PK/FK, claimed_qty, collected_qty, received_qty, status)

This split removes the partial dependencies from the relation that uses the composite key.

**Step 3 — Third Normal Form (3NF)**

Some descriptive details belong in other tables. The recipient's name belongs in Organization; food-item and category details belong in Donation_Item and Food_Category; volunteer details belong in Volunteer; and vehicle details belong in Vehicle. Pickup and delivery assignments are stored in their own relations. The resulting tables include:

ORGANIZATION(org_id PK, ...)

CLAIM(claim_id PK, recipient_org_id FK, claimed_at, status)

CLAIM_ITEM(claim_id PK/FK, item_id PK/FK, claimed_qty, collected_qty, received_qty, status)

DONATION_ITEM(item_id PK, ...)

PICKUP(pickup_id PK, claim_id FK, volunteer_id FK NULL, vehicle_id FK NULL, ...)

VOLUNTEER(volunteer_id PK, ...); VEHICLE(vehicle_id PK, ...)

DELIVERY(delivery_id PK, pickup_id FK UQ, volunteer_id FK, vehicle_id FK NULL, ...)

With this structure, the claim-line table does not need to repeat the recipient's name, food-item description, volunteer name or vehicle plate number.

**6.3 Why the final relations satisfy 3NF / BCNF**

For the functional dependencies listed in Section 5, each determinant is a candidate key or a declared alternate key. Examples include unique email addresses, phone numbers, vehicle plate numbers, item_id values and foreign keys that are made unique to represent one-to-one relationships.

The non-key attributes depend on their table's candidate key. In particular, Claim_Item uses the combined key (claim_id, item_id), and its non-key attributes depend on the full pair rather than on only one part of it.

The design also avoids storing descriptive facts through another non-key attribute. For example, Organization stores the ID of the approving user rather than that person's name, and Donation_Item stores category_id rather than repeating the category name.

Based on the functional dependencies identified for this design, the determinants are candidate keys. The relations therefore satisfy BCNF for the dependencies listed, and as a result they also satisfy 3NF.

**7. Intentional Non-Storage / Denormalization Decisions**

| **Value or design choice** | **Decision and justification** |
| --- | --- |
| Organization address | Stored as street and city, not as one composite address field. This follows Phase 3 and keeps components separately usable. |
| Donation_Item.item_id plus UNIQUE(donation_id,line_no) | A surrogate key is retained for convenient foreign-key references, while the unique pair preserves the weak entity's identifying rule. This is not a denormalized copy of data. |
| time_remaining and is_urgent | Not stored. Calculated from expiry_datetime and current time so values do not become stale. |
| remaining_qty | Not stored. Calculated from approved quantity minus quantities reserved by active claims, as described in Phase 3. |
| Inspection result | Not stored. Derived from approved_qty and rejected_qty. |
| Donation overall status | Not stored. Derived from the statuses of its Donation_Item rows. |
| Shortfall | Not stored. Calculated from claimed_qty and received_qty for each Claim_Item. |
| Audit_Log without FKs | Intentional history-preservation design from Phase 3. It stores table_name and record_id as plain values so logs remain even if a source row is deleted. |

The current design does not propose any further intentional denormalization.

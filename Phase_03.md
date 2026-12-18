**Food Rescue and Redistribution Management System**

**Phase 3: Entities, Attributes and Relationships**

Group 11 

| **Item** | **Details** |
| --- | --- |
| **Group Name** | Group 11 |
| **Member 1** | Dania Farooq (bcsf25m046) |
| **Member 2** | Minahil Nadeem (bcsf25m048) |
| **Github**** repo link** | https://github.com/daniafq/Food-Rescue-and-Redistribution-Management-System |

# 1. Entitities and their descriptions:

| serialno | **Entity** | **Description** | **Type** |
| --- | --- | --- | --- |
| 1 | Organization | A donor (restaurant, bakery, grocery store), NGO or shelter registered in the system. | Strong |
| 2 | System_User | A staff member who is an administrator or inspector. | Strong |
| 3 | Food_Category | A type of food; categories form a hierarchy (for example, Bakery Items > Bread). | Strong |
| 4 | Donation | One posting made by a donor. | Strong |
| 5 | Donation_Item | One food item inside a donation, with quantity and expiry. | Weak (depends on Donation) |
| 6 | Inspection | The recorded quality check of one item. | Strong |
| 7 | Claim | A request by an NGO or shelter for food. | Strong |
| 8 | Claim_Item | The quantity of one item included in one claim; also holds collected and received quantities. | Associative (M:N) |
| 9 | Volunteer | A person who performs pickups and deliveries. | Strong |
| 10 | Vehicle | A vehicle used for pickups and deliveries. | Strong |
| 11 | Pickup | One attempt to collect the food of a claim from the donor. | Strong |
| 12 | Delivery | The delivery of collected food to the recipient. | Strong |
| 13 | Distribution | The final receipttt record confirming what the recipient received. | Strong |
| 14 | Audit_Log | A record of changes to statuses and finalized records. | Strong (standalone) |

# 2. Entities and Attributes

## Organization

Donors, NGOs and shelters in one table, separated by orgg_type.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| org_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| name | VARCHAR(100) |  |  | No | Organization name |
| org_type | VARCHAR(10) |  |  | No | Donor / NGO / Shelter (CHECK) |
| donor_kind | VARCHAR(15) |  | Null | No | Restaurant / Bakery / Grocery; only for donors |
| street | VARCHAR(150) |  |  | No | Part of composite address |
| city | VARCHAR(50) |  |  | No | Part of composite address |
| phone | VARCHAR(20) |  |  | No | Contact number |
| email | VARCHAR(100) |  |  | Yes | Contact email |
| approval_status | VARCHAR(10) |  |  | No | Pending / Approved / Rejected; default Pending |
| approved_by | INT | FK | Null | No | References System_User; null until reviewed |
| registered_on | DATETIME |  |  | No | Default current time |

## System_User

Administrators and inspectors.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| user_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| full_name | VARCHAR(100) |  |  | No |  |
| email | VARCHAR(100) |  |  | Yes | Login/contact email |
| role | VARCHAR(10) |  |  | No | Admin / Inspector (CHECK) |
| is_active | BOOLEAN |  |  | No | Default 1 |

##  Food_Category

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| category_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| name | VARCHAR(50) |  |  | Yes | Category name |
| parent_category_id | INT | FK | Null | No | References Food_Category; null for top-level categories |

##  Donation

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| donation_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| donor_org_id | INT | FK |  | No | References Organization (must be a Donor) |
| posted_at | DATETIME |  |  | No | Default current time |
| (none) |  |  |  |  | A donation is cancelled by setting its items to Cancelled; the donation-level state is derived |

##  Donation_Item

Weak entity: an item cannot exist without its donation.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| item_id | INT AUTO_INCREMENT | PK |  | Yes | Surrogate identifier |
| donation_id | INT | FK |  | Part of unique key | References Donation (identifying relationship) |
| line_no | TINYINT |  |  | Part of unique key | Item number inside the donation (partial key); UNIQUE (donation_id, line_no) |
| category_id | INT | FK |  | No | References Food_Category |
| item_name | VARCHAR(100) |  |  | No | For example, Chicken biryani |
| quantity | DECIMAL(8,2) |  |  | No | Posted quantity; CHECK > 0 |
| unit | VARCHAR(10) |  |  | No | kg / litre / pack / piece (CHECK); reports total each unit separately |
| expiry_datetime | DATETIME |  |  | No | Must be after posting time |
| status | VARCHAR(15) |  |  | No | Available / Inspected / Claimed / Expired / Rejected / Cancelled; default Available |

## Inspection

One inspection per item.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| inspection_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| item_id | INT | FK |  | Yes | References Donation_Item; unique gives the 1:1 |
| inspector_id | INT | FK |  | No | References System_User (role Inspector) |
| inspected_at | DATETIME |  |  | No | Date and time of inspection |
| approved_qty | DECIMAL(8,2) |  |  | No | CHECK >= 0 |
| rejected_qty | DECIMAL(8,2) |  |  | No | CHECK >= 0 |
| reject_reason | VARCHAR(200) |  | Null | No | Required when rejected_qty > 0 |

## Claim

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| claim_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| recipient_org_id | INT | FK |  | No | References Organization (NGO or Shelter, approved) |
| claimed_at | DATETIME |  |  | No | Default current time |
| status | VARCHAR(15) |  |  | No | Accepted / Declined / Cancelled / Completed |

## Claim_Item

Associative entity resolving the M:N bw Claim and Donation_Item.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| claim_id | INT | PK, FK |  | Part of PK | References Claim |
| item_id | INT | PK, FK |  | Part of PK | References Donation_Item |
| claimed_qty | DECIMAL(8,2) |  |  | No | CHECK > 0 |
| collected_qty | DECIMAL(8,2) |  | Null | No | Set at pickup; must not exceed claimed_qty |
| received_qty | DECIMAL(8,2) |  | Null | No | Set at distribution; must not exceed collected_qty |
| status | VARCHAR(15) |  |  | No | Claimed / Picked Up / Delivered / Distributed / Failed; default Claimed |

## Volunteer

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| volunteer_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| full_name | VARCHAR(100) |  |  | No |  |
| phone | VARCHAR(20) |  |  | Yes | Contact number |
| availability_status | VARCHAR(15) |  |  | No | Available / Busy / Unavailable; default Available |

## Vehicle

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| vehicle_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| plate_no | VARCHAR(15) |  |  | Yes | Registration number |
| vehicle_type | VARCHAR(30) |  |  | No | Bike, van, pickup truck |
| is_available | BOOLEAN |  |  | No | Default 1 |

## Pickup

A pickup attempt for a claim; a failed attempt is followed by a new one.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| pickup_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| claim_id | INT | FK |  | No | References Claim |
| volunteer_id | INT | FK | Null | No | References Volunteer; null while pending |
| vehicle_id | INT | FK | Null | No | References Vehicle; optional |
| assigned_at | DATETIME |  | Null | No | When assigned |
| picked_at | DATETIME |  | Null | No | When collected |
| status | VARCHAR(10) |  |  | No | Pending / Completed / Failed; default Pending |
| fail_reason | VARCHAR(200) |  | Null | No | Required when status is Failed |

##  Delivery

Delivery of collected food; at most one per pickup.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| delivery_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| pickup_id | INT | FK |  | Yes | References Pickup; unique gives the 1:1 |
| volunteer_id | INT | FK |  | No | References Volunteer who delivers |
| vehicle_id | INT | FK | Null | No | References Vehicle; optional |
| delivered_at | DATETIME |  | Null | No | When delivered |
| status | VARCHAR(10) |  |  | No | Pending / Delivered / Failed; default Pending |
| fail_reason | VARCHARR(200) |  | Null | No | Required when status is Failed |
| retry_count | INT |  |  | No | Default 0 |

##  Distribution

 at most one per delivery.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| distribution_id | INT AUTO_INCREMENT | PK |  | Yes | Identifier |
| delivery_id | INT | FK |  | Yes | References Delivery; unique gives the 1:1 |
| received_at | DATETIME |  |  | No | When the recipient received the food |
| received_by | VARCHAR(100) |  |  | No | Name of the person who received it |
| remarks | VARCHAR(200) |  | Null | No | For example, shortage noted |

##  Audit_Log

Filled by triggers; has no foreign keys so history survives deletions.

| **Attribute** | **Data type** | **Key** | **Null?** | **Unique** | **Notes** |
| --- | --- | --- | --- | --- | --- |
| log_id | BIGINT AUTO_INCREMENT | PK |  | Yes | Identifier |
| table_name | VARCHAR(30) |  |  | No | Table that changed |
| record_id | INT |  |  | No | Key of the changed row |
| action | VARCHAR(10) |  |  | No | INSERT / UPDATE / DELETE |
| old_value | TEXT |  | Null | No | Previous value |
| new_value | TEXT |  | Null | No | New valuee |
| changed_by | VARCHAR(100) |  | Null | No | Database user |
| changed_at | DATETIME |  |  | No | Default current time |

# 3. Relationships

Participation is total (every instance must take part) or partial (may not). Each relationship is stated from both sides.

Audit_Log has no relationships on purpose: it stores table names and keys as plain values so log entries remain even if the original row is changed or removed.

| **S**** ****No.** | **Relationship** | **Cardinality** | **Participation** |
| --- | --- | --- | --- |
| 1 | A System_User (administrator) can approve multiple Organizations, but each Organization can be approved by only one administrator at most | 1:N | User is Partial Organization is Partial (null until reviewed) |
| 2 | A donor organization can post multiple donations, while each Donation is posted by only one donor organization. | 1:N | Donor is Partial Donation is Total |
| 3 | A Donation must contain at least one donation_Item, and each donation_Item belongs to only one donation. This is an identifying relationship that  will be used for weak entity sets | 1:N | Donation is Total Item is Total |
| 4 | A food_category can be have  multiple donation_Items, but each donation_Item belongs to only one food_category | 1:N | Category is Partial Item is Total |
| 5 | A food_category can have multiple child categories, while each category can have only one parent category at most. This is a recursive relationship. | 1:N ( | Parent is  Partial Child; Partial (top-level categories have no parent) |
| 6 | A donation_Item may have one Inspection, but every ite may not be inspected necessarily . Each Inspection belongs to exactly one donation_Item. | 1:1 | Item IS  Partial (not yet inspected); Inspection IS S Total |
| 7 | A System_User (inspector) can perform many Inspections, but each Inspection is performed by only one inspector. | 1:N | User is Partial; Inspection is Total |
| 8 | A recipient organization, such as an NGO or Shelter, can make multiple Claims. Each Claim is made by  one recipient Organization. | 1:N | Recipient is Partial; Claim is  Total |
| 9 | A Claim can have  one or more donation_items, and the same donation_item can be included in multiple Claims. The claim_item entity is used to connect them and store the requested quantity. | M:N | Claim is  Total; Item is  Partial |
| 10 | A Claim can have multiple Pickups or no Pickups. If a pickup fails, another Pickup record is created for the same Claim. Each Pickup belongs to one Claim.only | 1:N | Claim is Partial While Pickup isTotal |
| 11 | A Volunteer can be assigned to multiple Pickups, but each Pickup can have only one volunteer. A little thing to be noted is that  volunteer is not required when the Pickup is still pending. | 1:N | Volunteer isPartial Pickup is Partial |
| 12 | A Vehicle can be used for multiple Pickups, while each Pickup can use at most one Vehicle. | 1:N | Vehicle isPartial Pickup is Partial |
| 13 | A Pickup may result in one delivery, but not every Pickup has to result in a Delivery. Each Delivery is linked to exactly one Pickup. | 1:1 | Pickup is Partial Deliveryis Total |
| 14 | A volunteer can have many  deliveries, but each delivery is handled by exactly one volunteer. | 1:N | Volunteer isPartial; Delivery is Total |
| 15 | A vehicle can be used in multiple deliveries, while each delivery can use at most one vehicle. | 1:N | Vehicle is Partial; Delivery isPartial |
| 16 | A Delivery may be confirmed by one distribution record. Each Distribution record is connected to one delivery only . | 1:1 | Delivery isPartial; Distribution is  Total |

# 4. Weak Entities and the special attributes

| **Kind** | **Where** | **Explanation** |
| --- | --- | --- |
| Weak entity | Donation_Item | Each item belongs to a donation and cannot exist alone. The donation ID and line number identify each item. Deleting a Donation also deletes its items. An extra ID (item_id) will make linking with other tables easier.. |
| Associative entity | Claim_Item | Gives  the M:N between Claim and Donation_Item. It is  identified by the pair (claim_id, item_id). |
| Composite attribute | Organization.address | Made of street and city and it will be sored in two columns |
| Multivalued attribute | None stored | An organization could have several phone numbers, but one contact phone per organization and volunteer ,no separate table needed |
| Derived attribute | time_remaining, is_urgent | Calculated from expiry_datetime and the current time ,not stored. |
| Derived attribute | remaining_qty (Donation_Item) | approved_qty –(the sum of claimed_qty ) from active claims it will be calculated in a view or query. |
| Derived attribute | Inspection result | Approved, partially approved or rejected, worked out from approved_qty and rejected_qty. |
| Derived attribute | Donation overall status | Worked out from the statuses of its items, including whether the whole donation is cancelled. |
| Derived attribute | Shortfall | claimed_qty minus received_qty per claim line. |

# 5. Business Rules

Each rule is enforced by the database, not only by an application. Mechanisms: CHECK constraint, UNIQUE, foreign key, trigger, transaction with row locking, or privileges.

| **ID** | **Business rule** | **Table(s)** | **Enforcement** |
| --- | --- | --- | --- |
| 1 | A donation item cannot be posted with an expiry , and expiry must be after the posting time. | Donation_Item | Trigger (BEFORE INSERT) |
| 2 | Quantities must be greater than zero, approved and rejected quantities cannot be negative, and the unit must be kg, litre, pack or piece. | Donation_Item, Inspection, Claim_Item | CHECK constraints |
| 3 | Organization of type NGO or Shelter with approval_status Approved can make a claim. | Claim | Trigger (BEFORE INSERT) |
| 4 | Total claimed quantity of an item cannot exceed its approved quantity so it confirms that food is never promised twice. | Claim_Item | Trigger plus transaction with SELECT ... FOR UPDATE |
| 5 | Approved plus rejected quantity cannot exceed the posted quantity of the item. | Inspection | Trigger (BEFORE INSERT/UPDATE) |
| 6 | Only the approved quantityy can be claimed; an item with no approved quantity cannot be claimed. | Claim_Item | Trigger (BEFORE INSERT) |
| 7 | An expired item cannot be claimed, picked up or delivered. | Claim_Item, Pickup, Delivery | Triggers (BEFORE INSERT/UPDATE) |
| 8 | Collected quantity cannot exceed claimed quantity, and received quantity cannot exceed collected quantity. | Claim_Item | CHECK constraint |
| 9 | An item can be cancelled only before it has been picked up; cancelling a donation cancels all its items. | Donation_Item | Trigger (BEFORE UPDATE) |
| 10 | Only a volunteer whose status is Available can be assigned, and a vehicle cannot be on two active tasks at once. | Pickup, Delivery | Triggers (BEFORE INSERT/UPDATE) |
| 11 | Inspection and distribution records can be changed only by an administrator, and every such change is logged. | Inspection, Distribution, Audit_Log | GRANT/REVOKE plus audit triggers |
| 12 | Each pickup has at most one delivery, each delivery at most one distribution, and each item at most one inspection; emails, phone numbers and plate numbers are unique. | Inspection, Delivery, Distribution, Organization, Volunteer, Vehicle | UNIQUE constraints and foreign keys |
| 13 | Only an approved organization of type donor can post a donation | Donation | Trigger (BEFORE INSERT) |
| 14 | A rejected or failed record must state a reason i.e reject_reason when rejected_qty > 0   fail_reason when status is Failed. | Inspection, Pickup, Delivery | CHECK constraints |
| 15 | All items in one claim must belong to the same donation  so one pickup collects from one donor location. | Claim_Item | Trigger (BEFORE INSERT) |

Group 11 – Phase 3 – Page 1

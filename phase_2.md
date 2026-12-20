# Food Rescue and Redistribution Management System
## Phase 2
**Group 11 | Database Systems Semester Project**
Members: Dania Farooq (bcsf25m046)
Minahil Nadeem (bcsf25m048)
GitHub repository: https://github.com/daniafq/Food-Rescue-and-Redistribution-Management-System

## PURPOSE AND SCOPE
This document says what our Food Rescue and Redistribution Management System has to store, enforce and report. It feeds into the later phases: entities, ERD, schema, SQL scripts and testing.
The system follows surplus food from the moment a donor offers it until it is distributed, expired, rejected or cancelled. That covers registration and approval, donations and their items, expiry tracking, inspection, claims, pickup and delivery, the final receipt, and reports.

### 1.2 Definitions
- Donor: a restaurant, bakery or grocery store with surplus food.
- Recipient: an approved NGO or shelter.
- Donation / item: a donation is one posting; an item is one food line in it, with quantity, unit and expiry.
- Claim: a recipient asking for some quantity of one or more items.
- Urgent item: an item close to its expiry time, shown first.
- Donor: a restaurant, bakery or grocery store with surplus food.
- Recipient: an approved NGO or shelter.
- Donation / item: a donation is one posting; an item is one food line in it, with quantity, unit and expiry.
- Claim: a recipient asking for some quantity of one or more items.
- Urgent item: an item close to its expiry time, shown first.

### 1.3 Audience
The course instructor and TA.

### 1.4 Problem statement
Restaurants, bakeries and grocery stores throw away edible food every day, while NGOs and shelters struggle to feed people. Donors don't know who needs food, charities don't know what is available or how long it stays safe, and nobody can say how much food was saved or wasted. Our system gives them one place to coordinate and records every step.

### 1.5 Objectives
- Cut food waste by getting surplus food to people in time.
- Give donors, recipients, volunteers and administrators one place to coordinate.
- Make sure only safe, unexpired, inspected food is distributed.
- Keep a full record of every donation, from offer to outcome.
- Give reports on donations, distribution and wastage.

## 2. Stakeholders and User Classes
| Stakeholder   | What they do   | How they use the data   | Access   |
| --- | --- | --- | --- |
| Administrator   | Approves organisations, assigns pickups, reviews reports   | Reads and writes everything; only one who can change finalized records   | Full   |
| Donor   | Posts surplus food   | Adds donations, cancels own, reads own history   | Own donations   |
| NGO / Shelter   | Claims food, confirms receipt   | Reads available food, makes claims, records receipt   | Available food and own claims   |
| Volunteer   | Does pickups and deliveries   | Reads own assignments, updates their status   | Own assignments   |
| Inspector   | Checks food quality   | Records inspections   | Adds inspections only   |

## 3. Data Collection and Sources
Real data would come from registration forms (checked by an administrator), donor posting forms, the inspector's checklist, volunteers' trip logs and the shelter's receiving register. For the project we will generate realistic sample data with scripts.

### Interview
We interviewed a person from the Rizq Trust and it showed that organisations need an easy way to find available food, check its expiry date and quantity, and arrange pickups. These findings influenced our requirements for food inspection, food claims, volunteer assignments and delivery records.

## 4. Functional Requirements
*The system shall…*
- FR-01 (Must): register donors (restaurant, bakery, grocery store), NGOs and shelters with name, address, phone and email.
- FR-02 (Must): let an administrator approve or reject an organisation and record who decided.
- FR-03 (Must): register volunteers and vehicles, each with an availability status.
- FR-04 (Must): keep staff users (administrators and inspectors) with their roles.
- FR-05 (Must): let an approved donor post a donation with one or more items.
- FR-06 (Must): record each item's description, category, quantity, unit (kg, litre, pack, piece) and expiry.
- FR-07 (Must): reject an item with a past expiry or a quantity of zero or less.
- FR-08 (Should): keep food categories in a hierarchy, such as Bakery Items then Bread.
- FR-09 (Must): let a donor cancel an item or donation that has not been picked up.
- FR-10 (Must): let a donor see the status and history of their own donations.
- FR-11 (Must): work out the time left before expiry and mark items close to expiry as urgent.
- FR-12 (Must): mark an item Expired once its expiry passes, and block it from being claimed, picked up or delivered.
- FR-13 (Must): record one inspection per item (inspector, time, approved quantity, rejected quantity, reason) and work out the result from the quantities.
- FR-14 (Must): allow only the approved quantity of an item to be claimed.
- FR-15 (Must): let approved recipients browse available, unexpired items.
- FR-16 (Must): let a recipient claim one or more items of the same donation, in full or in part, leaving the rest available to others.
- FR-17 (Must): never allow more than the approved quantity to be claimed, and refuse claims from unapproved organisations.
- FR-18 (Should): record claims that are declined or cancelled.
- FR-19 (Must): create a pickup for a claim and assign an available volunteer and, if needed, a vehicle; it stays Pending, and is for the administrator, until someone is assigned.
- FR-20 (Must): record the pickup time and quantity collected, or a failure with its reason, and allow a new attempt after a failure.
- FR-21 (Must): create a delivery for a completed pickup, record its status, failure reason and retry count, and allow a retry only while the food is unexpired.
- FR-22 (Must): record the final receipt (when, who received it, quantity per item, remarks) and show any shortfall against the quantity claimed.
- FR-23 (Must): keep the current status of every item, claim, pickup and delivery.
- FR-24 (Must): log every status change and every change to a finalized record, and let only an administrator change inspection and distribution records.
- FR-25 (Must): report the top donors by quantity, the shelters that received the most, and how much food was distributed, expired and left uncollected.
- FR-26 (Should): report donations by category and period, volunteer activity, and successful versus failed deliveries.
- FR-27 (Could): list urgent items and pending pickups for administrators.

## 5. Data Requirements
What is stored: organisations, staff users, volunteers, vehicles, food categories, donations and items, inspections, claims and claimed items, pickups, deliveries, distribution records and an audit log.
Volume: the sample will have info about organisations ( donors, NGOs, shelters), volunteers, vehicles, donations with items, and several hundred claims, trips and receipts. The audit log is the largest table, at 2000 or more rows. A real deployment would grow by thousands of donations a year.
The real numbers are not mentioned ……they can vary
Retention: donation, claim, trip and distribution records for 5 years; audit log for 3 years online, then archived; organisations, volunteers and vehicles while active.

### Data quality:
Quantities are positive and have a valid unit; expiry is after posting time; statuses only take allowed values.
Emails, phone numbers and plate numbers are unique.
Every item has a category; every failure or rejection has a reason.
Quantities never grow along the chain: claimed, then collected, then received.
Every foreign key points to a real row, so there are no orphan records.

## 6. Business Rules
*All of these are enforced by the database, not just an application. FRs affected are in brackets.*
- BR-01: An item cannot be posted with an expiry in the past, and expiry must be after the posting time. [FR-06, FR-07] Stored procedure and CHECK
- BR-02: Quantities must be above zero, approved and rejected quantities cannot be negative, and the unit must be kg, litre, pack or piece. [FR-06, FR-07, FR-13] CHECK
- BR-03: Only an approved NGO or shelter can make a claim. [FR-02, FR-17] Stored procedure
- BR-04: The total claimed quantity of an item cannot exceed its approved quantity, so food is never promised twice. [FR-16, FR-17] Stored procedure and transaction with row lock
- BR-05: Approved plus rejected quantity cannot exceed the posted quantity. [FR-13] Stored procedure
- BR-06: Only the approved quantity can be claimed. [FR-14, FR-16] Stored procedure
- BR-07: An expired item cannot be claimed, picked up or delivered. [FR-12] Stored procedures
- BR-08: Collected quantity cannot exceed claimed quantity, and received cannot exceed collected. [FR-20, FR-22] CHECK
- BR-09: An item can be cancelled only before pickup; cancelling a donation cancels its items. [FR-09] Stored procedure
- BR-10: Only an Available volunteer can be assigned, and a vehicle cannot be on two active tasks at once. [FR-03, FR-19, FR-21] Stored procedures
- BR-11: Only an administrator can change inspection and distribution records, and every change is logged. [FR-24] GRANT/REVOKE and audit log written by stored procedures
- BR-12: Each item has at most one inspection, each pickup one delivery, each delivery one distribution record; emails, phones and plate numbers are unique. [FR-01, FR-03, FR-21, FR-22] UNIQUE and foreign keys
- BR-13: Only an approved donor can post a donation. [FR-02, FR-05] Stored procedure
- BR-14: Rejections and failures must give a reason. [FR-13, FR-20, FR-21] CHECK
- BR-15: All items in one claim must come from the same donation, so one pickup visits one donor. [FR-16] Stored procedure

## 7. Non-Functional Requirements
Performance: good
Integrity and consistency: all keys and constraints are in the schema; multi-step actions such as claiming run as transactions.
Concurrency: two recipients cannot claim the same quantity at once (row locking).
Security and privacy: access goes through database roles; people see only their own rows, and contact details are limited to administrators and the owner.
Auditability: changes are logged and normal users cannot delete the log.
Backup and availability: weekly full backup and daily log backup, with a restore test; the database can be restored within an hour.
Scalability: the design handles 100 times the sample data.
Reproducibility: scripts run on a clean database.

## 8. Use Cases

<img width="940" height="784" alt="image" src="https://github.com/user-attachments/assets/b5b80ff8-5eb8-4baa-a32f-441956c2340c" />


#### **Post donation. Actor: donor. Precondition: the donor is approved.**
**Main flow:** the donor adds a donation with one or more items; the system checks expiry and quantity, saves the items as Available and logs it.
**Alternate flow:** a past expiry or non-positive quantity is rejected with an error; an unapproved donor is refused.
**Postcondition:** the items are visible to approved recipients.

#### **Inspect food item. Actor: inspector.**
**Precondition:** the item is available, unexpired and not yet inspected.
**Main flow:** the inspector enters approved and rejected quantities and a reason if needed; the system checks them against the posted quantity and sets the item to Inspected.
**Alternate flow:** if everything is rejected the item is Rejected and never distributed; quantities above the posted amount are refused.
**Postcondition:** the inspection is saved and only an administrator can change it.

#### **Browse and claim food. Actor: NGO or shelter.**
**Precondition:** the organisation is approved and inspected, unexpired items exist.
**Main flow:** the recipient picks items from one donation and enters quantities; the system locks the rows, checks the approved quantity still covers it and saves the claim.
**Alternate flow:** if someone else took the quantity first, the claim is refused or reduced; unapproved organisations and expired items are refused.
**Postcondition:** a claim exists and a pickup can be created.

#### **Complete or fail pickup. Actor: volunteer.**
**Precondition:** the pickup is assigned to them and the food is unexpired.
**Main flow:** the volunteer collects the food and records the time and quantity; the system checks it against the claim and marks the pickup Completed.
**Alternate flow:** if the volunteer can't collect, the pickup is marked Failed with a reason and a new attempt is made; if nobody is available it stays Pending and is flagged.
**Postcondition:** the collected quantity is recorded and delivery can start.

#### **Approve organisation. Actor: administrator.**
**Precondition:** the organisation is registered and Pending.
**Main flow:** the administrator reviews it and approves it; the system sets Approved, records who decided and when, and logs it.
**Alternate flow:** if not acceptable, it is Rejected and cannot post or claim.
**Postcondition:** an approved donor can post donations, and an approved NGO or shelter can claim food.

#### **Deliver food and confirm receipt. Actors: volunteer, NGO or shelter.**
**Precondition:** the pickup is Completed and the food is unexpired.
**Main flow:** the volunteer delivers and the delivery is marked Delivered; the recipient records the time, receiver, quantity per item and remarks; the system checks received does not exceed collected and saves it.
**Alternate flow:** if delivery fails, it is marked Failed with a reason and retried only while the food is unexpired; any shortfall is noted.
**Postcondition:** the distribution is recorded and only an administrator can change it.

## 9. Assumptions, Constraints and Risks

### Assumptions
- Users enter accurate information, including expiry times.
- Inspection happens before a claim, since only the approved quantity can be claimed.
- Teams are represented by their volunteers; each pickup and delivery goes to one volunteer.
- Items that pass expiry uncollected are marked Expired; reports separate never-claimed food (uncollected) from distributed food using the claim and pickup records.
- A donation's overall status is worked out from its items, not stored.
Constraints: one DBMS (MySQL), two people, weekly deadlines, and a limited sample data set. The database is the main deliverable; any app layer uses our own SQL with no other apps -generated tables.

### Top 5 risks
- The schema gets too big to finish.
- ERD, schema, scripts and queries drift aparte.
- Rules exist only on paper.
- Sample data is too small or unrealistic.

## 10. Traceability Matrix
| Requirement   | Tables   | Rules and planned check   |
| --- | --- | --- |
| FR-01, FR-02   | Organization, System_User   | BR-03, BR-12, BR-13; test registration and approval   |
| FR-03   | Volunteer, Vehicle   | BR-10, BR-12; test availability   |
| FR-04   | System_User   | Security roles and GRANTs   |
| FR-05, FR-06, FR-07   | Donation, Donation_Item   | BR-01, BR-02, BR-13; procedure and CHECK tests   |
| FR-08   | Food_Category   | Self-join query on categories   |
| FR-09, FR-10   | Donation, Donation_Item   | BR-09; query of own donations   |
| FR-11, FR-12   | Donation_Item   | BR-07; urgent items query; expired test   |
| FR-13, FR-14   | Inspection   | BR-02, BR-05, BR-06, BR-14; procedure tests   |
| FR-15, FR-16, FR-17, FR-18   | Claim, Claim_Item   | BR-03, BR-04, BR-06, BR-15; claim procedure; concurrency test   |
| FR-19, FR-20   | Pickup, Volunteer, Vehicle   | BR-08, BR-10, BR-14; failed and pending pickup tests   |
| FR-21   | Delivery   | BR-07, BR-10, BR-14; retry test   |
| FR-22   | Distribution, Claim_Item   | BR-08, BR-12; shortfall query   |
| FR-23   | Item, Claim, Pickup, Delivery   | Status tests   |
| FR-24   | Audit_Log, Inspection, Distribution   | BR-11; audit logging in procedures; privilege test   |
| FR-25, FR-26, FR-27   | Organization, Donation_Item, Claim_Item, Volunteer, Delivery   | Report queries   |

## 11. Supporting Artifacts
<img width="940" height="435" alt="image" src="https://github.com/user-attachments/assets/c3f70984-62b6-4f7d-a1bd-1a604eba0589" />

### Project plan
Figure 2: Project plan (Gantt chart)
Both of us do each phase with coordination . We swap roles in Phases so each of us practises design and development, and both of us will be able to explain the whole system.
Version control: one shared Git repository with both of us and the TA added; each phase is tagged (for example phase2) and we both commit regularly.
Change log: [29-11-26], first submission. Changes after TA feedback will be listed here with the reason.

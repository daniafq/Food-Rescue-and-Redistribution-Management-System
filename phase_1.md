# Database Systems Semester Project — Phase 1 Proposal
## Food Rescue and Redistribution Management System

---

## 1. Group Details

| Field | Details |
| :--- | :--- |
| **Group Name** | Group 11 |
| **Member 1** | Dania Farooq (`bcsf25m046`) |
| **Member 2** | Minahil Nadeem (`bcsf25m048`) |
| **Assigned Roles** | Both members work together on every phase and rotate primary roles (*Project Manager / Requirements Analyst* and *Data Architect / Database Developer*) so both understand and can explain the entire system. |
| **GitHub Repository** | [Food-Rescue-and-Redistribution-Management-System](https://github.com/daniafq/Food-Rescue-and-Redistribution-Management-System) *(both members added as contributors; shared with TA)* |
| **Selected DBMS** | MySQL |
| **Project Title** | Food Rescue and Redistribution Management System |

---

## 2. Problem Statement

Restaurants, bakeries, and grocery stores throw away edible surplus food every day, while NGOs and shelters struggle to feed people. Donors do not know who needs food, charities do not know what food is available or how long it stays safe, and there is no reliable record of how much food was saved or wasted. 

Our **Food Rescue and Redistribution Management System** gives donors, recipients, inspectors, volunteers, and administrators one centralized place to coordinate and keeps a complete database record of every donation from posting to final outcome (*distributed*, *expired*, *rejected*, or *cancelled*).

---

## 3. Who Will Use This System (Stakeholders)

| Stakeholder | Role and Interaction |
| :--- | :--- |
| **Administrator** | Approves or rejects registered organizations, assigns pickups, monitors urgent items and pending pickups, reviews reports, and is the only user allowed to change finalized inspection and distribution records. |
| **Donor** *(Restaurant, Bakery, Grocery Store)* | Registers their organization, posts surplus food donations with items, cancels unpicked items or donations, and checks their own donation history. |
| **NGO / Shelter** | Registers their organization, browses available unexpired food, submits claims for full or partial quantities, and confirms final receipt. |
| **Volunteer** | Checks assigned pickup and delivery tasks and updates their status, collected quantities, or failure reasons. |
| **Inspector** | Checks food quality prior to distribution and records approved quantities, rejected quantities, and rejection reasons. |

---

## 4. Why This Topic Is Important and Unique

* **Real Social Impact:** Helps reduce everyday food waste while connecting safe surplus food directly to NGOs and shelters that need it.
* **Rich Data and Business Rules:** Goes beyond simple record storage by tracking food expiry, quality inspections, partial claims, pickup and delivery retries, final receipt shortfalls, and a full audit log.
* **Unique Topic:** Focuses specifically on surplus food rescue, safety checks, and redistribution logistics rather than generic restaurant ordering, inventory, or e-commerce systems.

---

## 5. Sample Questions the Database Should Answer

1. Which donors contribute the largest quantity of food, and which NGOs or shelters receive the most?
2. How much food was successfully distributed compared to food that expired or was left uncollected, and what are the shortfalls between claimed and received quantities?
3. Which available items are closest to expiry (urgent items), which pickups are still pending assignment, and how many deliveries succeeded versus failed?

---

## 6. Initial List of Entities (14 Entities)

| # | Entity | Description |
| :--- | :--- | :--- |
| 1 | `Organization` | Donors (restaurants, bakeries, grocery stores), NGOs, and shelters. |
| 2 | `System_User` | Staff users including administrators and inspectors. |
| 3 | `Food_Category` | Hierarchical categories for food items (for example, Bakery Items and Bread). |
| 4 | `Donation` | A surplus food posting made by an approved donor. |
| 5 | `Donation_Item` | An individual food item inside a donation with quantity, unit, expiry, and status. |
| 6 | `Inspection` | The quality check record for one item (approved quantity, rejected quantity, and reason). |
| 7 | `Claim` | A request by an approved NGO or shelter for food. |
| 8 | `Claim_Item` | Links claims and donation items, storing claimed, collected, and received quantities. |
| 9 | `Volunteer` | A person who performs pickups and deliveries, with availability status. |
| 10 | `Vehicle` | A vehicle used for pickups and deliveries, with plate number, type, and availability. |
| 11 | `Pickup` | An attempt to collect claimed food from a donor. |
| 12 | `Delivery` | The delivery of collected food to the recipient organization. |
| 13 | `Distribution` | The final receipt confirming when food was received, by whom, and remarks. |
| 14 | `Audit_Log` | A standalone log recording status changes and updates to finalized records. |

---

## 7. Optional Application Track Plan

The database itself is the main deliverable for this project. We may optionally build a simple frontend and backend layer later using AI assistance once the core MySQL database is complete, connecting directly with our own SQL queries rather than auto-generated tables.

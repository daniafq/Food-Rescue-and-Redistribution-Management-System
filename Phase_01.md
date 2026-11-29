# Food Rescue and Redistribution Management System

**Course:** Database Systems – Semester Project
**Project Document (PRD)**

## 1. Group Information

| Item | Details |
|---|---|
| Group Name | Group 11 |
| Member 1 | Dania Farooq (Roll No. 46) – Project Manager and Database Designer |
| Member 2 | Minahil Nadeem (Roll No. 48) – Requirements Analyst and Database Developer |
| GitHub Repository | https://github.com/daniafq/Food-Rescue-and-Redistribution-Management-System |
| Proposed DBMS | MySQL |

---

## 2. Problem Statement

The Food Rescue and Redistribution Management System aims to reduce food waste by connecting restaurants, bakeries and grocery stores with NGOs and shelters. It will manage surplus food donations, expiry dates, food inspections, pickups and deliveries to ensure that usable food reaches people in need on time. The system will also help track food availability, monitor successful distributions and reduce unnecessary wastage through better coordination between donors and charitable organizations.

## 3. Project Overview

Every day, restaurants, bakeries and grocery stores end up with perfectly edible surplus food that gets thrown away, while NGOs and shelters struggle to feed people in need. The main reason is poor coordination: donors do not know who needs food, and charities do not know what food is available, where, and for how long it stays safe.

The **Food Rescue and Redistribution Management System** is a system that connects food donors with NGOs and shelters. It manages the complete journey of surplus food: from the moment a donor offers it, through expiry tracking, quality inspection, pickup and delivery, until it reaches the shelter and is recorded as distributed (or as wasted, if it could not be saved).

## 4. Project Aims

1. Reduce food waste by getting surplus food to people in time.
2. Give donors, NGOs and shelters one organized place to coordinate.
3. Make sure only safe, unexpired food is distributed.
4. Keep a complete, traceable record of every donation, from offer to final outcome.
5. Provide reports that help organizations understand donations, distribution and wastage.

## 5. Importance and Uniqueness of the Project

This project is important because a significant amount of usable food is wasted while many people struggle to access sufficient food. The proposed system will provide an organized way to connect food donors with organizations that can distribute surplus food to needy communities. Its uniqueness lies in managing the complete food donation process, including food expiry tracking, quality inspections, collection, transportation and final distribution. It will also provide useful reports about food donations, successful deliveries and wastage, helping organizations make better decisions.

## 6. Problems This System Will Solve

| Problem Today | How the System Addresses It |
|---|---|
| Donors do not know which NGO or shelter needs food | Donors list surplus food and approved NGOs/shelters can see and claim it |
| Food expires before it is collected | Every donation carries an expiry date/time; the system flags items that are close to expiry and blocks expired items from being distributed |
| Unsafe or poor-quality food reaches people | Donations pass through a recorded inspection step before distribution |
| Pickups and deliveries are unorganized | Pickups and deliveries are assigned to specific volunteers/teams and vehicles and tracked until completion |
| No record of who donated or received what | Every donation, pickup, delivery and distribution is recorded |
| Nobody knows how much food was saved versus wasted | Reports show distributed, expired and uncollected quantities |

## 7. Stakeholders and What They Can Do

The main stakeholders of the proposed system are:

**1. Food Donors (restaurants, bakeries, grocery stores)** – Restaurants, bakeries and grocery stores that donate surplus food.
- Register themselves and their pickup location.
- Post surplus food with type, quantity, and expiry date/time.
- Track the status of their donations.
- View their own donation history.

**2. NGOs and Charitable Organizations** – Organizations that collect and distribute donated food.
- Register and be approved by an administrator.
- Browse available donations and request/claim them.
- Arrange collection and distribute food to shelters or communities.

**3. Shelters** – Places that receive food for people in need.
- Register and be approved by an administrator.
- Request/receive food and confirm what they actually received.

**4. Volunteers** – Individuals who help with food collection and distribution.
- Register and mark availability.
- Be assigned to pickups and deliveries and update their status.

**5. Collection and Delivery Teams** – People responsible for transporting donated food.
- Be assigned pickups and deliveries using available vehicles.
- Report completion or failure of a trip.

**6. System Administrators** – People who manage records and monitor system activities.
- Approve or reject donors, NGOs and shelters.
- Manage records, resolve conflicts and monitor system activity.
- Generate and review reports.

## 8. Sample Database Questions

The database should be able to answer the following questions:

1. Which restaurants, bakeries and grocery stores have donated the highest quantity of food?
2. Which shelters have received the most food donations, and how much food have they received?
3. How much donated food was successfully distributed, and how much expired or remained uncollected?

## 9. Initial List of Possible Entities

The following entities may be included in the database:

1. Donor
2. Food Item
3. Food Category
4. Donation
5. NGO
6. Shelter
7. Volunteer
8. Pickup
9. Delivery
10. Food Inspection
11. Location
12. Vehicle
13. Distribution Record

These entities will help maintain organized records of donors, donations, food items, organizations, volunteers and distribution activities.

## 10. What the System Will Do and How It Will Behave

### 10.1 Registration and Approval
- Donors, NGOs, shelters and volunteers can be registered in the system.
- NGOs and shelters must be approved by an administrator before they can claim food.
- Each donor, NGO and shelter has a location/contact so that pickups and deliveries can be planned.

### 10.2 Donation Posting
- A donor can post one donation containing one or more food items.
- Each food item belongs to a category (for example: cooked meals, bakery items, packaged goods, fresh produce).
- Each item has a quantity, a unit, and an expiry date/time.
- The system will not accept a donation whose expiry date has already passed.

### 10.3 Expiry Tracking
- The system keeps track of the time remaining for every donated item.
- Items close to expiry are marked as urgent so they can be collected first.
- Items that pass their expiry before distribution are marked as **Expired** and can no longer be picked up or delivered.

### 10.4 Food Inspection
- Before food is distributed, it is inspected and the result is recorded (Approved, Partially Approved, or Rejected), along with who inspected it and when.
- Only approved food moves forward to distribution.
- Rejected food is recorded as rejected/wasted, with the reason.

### 10.5 Claiming Food
- An approved NGO or shelter can request an available donation.
- A donation (or the remaining quantity of it) can only be allocated to one recipient at a time, so the same food is never promised twice.
- A recipient can claim part of a donation if it cannot take all of it; the remaining quantity stays available for others.

### 10.6 Pickup
- Once a donation is claimed, a pickup is arranged from the donor's location.
- A pickup is assigned to a volunteer or collection team and, where needed, a vehicle.
- The system records the pickup time and the quantity actually collected.

### 10.7 Delivery
- Collected food is delivered to the NGO or shelter.
- The system records who delivered it, which vehicle was used, when it was delivered, and the final status (Delivered, Failed, or Partially Delivered).

### 10.8 Distribution Record
- When the recipient receives the food, the quantity received is recorded.
- This creates the final record of what was actually distributed to people in need.

### 10.9 Donation Lifecycle
Every donation moves through clear statuses, so its current state is always known:

`Available → Inspected → Claimed → Picked Up → Delivered → Distributed`

At any stage, it may instead end as **Expired**, **Rejected**, **Uncollected** or **Cancelled**.

### 10.10 Reports
The system will provide reports that answer, at minimum, the three sample database questions listed in Section 8 (highest-donating donors, shelters that received the most donations and how much, and the amounts distributed, expired and uncollected).

Additional reports planned: donations by category, donations over a selected time period, volunteer and team activity, and number of successful versus failed deliveries.

## 11. Scenarios the System Will Handle

| # | Scenario | Expected System Behavior |
|---|---|---|
| 1 | **Normal flow:** donor posts food, NGO claims it, it is inspected, picked up, delivered and distributed | Each step is recorded and the donation reaches Distributed status |
| 2 | **Food expires before anyone claims it** | Donation is marked Expired and counted under wastage in reports |
| 3 | **Food expires after being claimed but before pickup** | Pickup is blocked, donation is marked Expired, and the recipient is not shown it as deliverable |
| 4 | **Food fails inspection** | Food is marked Rejected with a reason, and is never sent for distribution |
| 5 | **Only part of the food passes inspection** | Only the approved quantity moves forward; the rest is recorded as rejected |
| 6 | **Two NGOs request the same donation** | Only one request is accepted for the same quantity; the other is declined or offered what remains |
| 7 | **An NGO takes only part of a donation** | Remaining quantity stays available for other recipients |
| 8 | **Nobody claims the food in time** | Donation is marked Uncollected (or Expired) and included in wastage reports |
| 9 | **Donor cancels a donation** | If not yet picked up, the donation is marked Cancelled and removed from the available list |
| 10 | **No volunteer or vehicle available for pickup** | The pickup stays in a pending state and is flagged so an administrator can reassign it |
| 11 | **A volunteer or team cannot complete a pickup** | The pickup is marked Failed and can be reassigned to someone else |
| 12 | **Delivery fails** | Delivery is marked Failed with a reason; it can be retried if the food is still unexpired |
| 13 | **Shelter receives less than what was sent** | The actual received quantity is recorded, and the difference is visible in reports |
| 14 | **An unapproved NGO or shelter tries to claim food** | Request is not allowed until an administrator approves them |
| 15 | **Donor posts food with an invalid expiry date or quantity** | The donation is rejected with a clear error |

## 12. Project Scope

### 12.1 Included in Scope
- Registration and approval of donors, NGOs, shelters and volunteers.
- Posting and managing food donations with categories, quantities and expiry dates.
- Expiry tracking and urgency marking.
- Food inspection records and results.
- Claiming of donations by NGOs and shelters, including partial claims.
- Pickup assignment, delivery assignment, and status tracking with volunteers/teams and vehicles.
- Recording of final distribution and received quantities.
- Handling of expired, rejected, uncollected and cancelled donations.
- Reports on donations, distribution, wastage and activity.
- Administrator controls for approving users and managing records.

### 12.2 Excluded from Scope
- Online payments, fundraising or money donations.
- Donations of non-food items (clothes, medicine, furniture, etc.).
- Donations from individual households (only restaurants, bakeries and grocery stores are supported as donors).
- Selling food or any commercial transactions.
- Automatic route planning, optimization or live traffic handling.
- Real-time GPS tracking of vehicles and volunteers.

## 13. What the System Will NOT Do or Support

- It will **not** physically verify food quality; it only records the result of an inspection performed by a person.
- It will **not** guarantee that food will be collected or delivered. It records and coordinates; the actual work is done by people.
- It will **not** automatically choose the "best" NGO or shelter; recipients claim donations, or administrators assign them.
- It will **not** provide a public mobile app or live notifications (SMS, email or push alerts).
- It will **not** handle legal, tax or certificate paperwork for donors.
- It will **not** predict future food surplus or demand.
- It will **not** provide maps, navigation or distance calculations.
- It will **not** support multiple countries, currencies or languages.
- It will **not** let users change inspection records or past distribution records once finalized, except through an administrator.

## 14. Assumptions and Constraints

- Donors, NGOs and shelters will enter accurate information, including expiry dates.
- Inspections are carried out by a person and entered into the system.
- Volunteers and teams are available as per the schedule they declare.
- The system is built as a database-driven application using MySQL for a university semester project, with a limited set of users and sample data.
- Reports are generated from the data entered in the system; their accuracy depends on that data being entered correctly.

## 15. Expected End Product

At the end of the project, the system should be able to:

1. Take a food donation from a donor all the way to a final recorded outcome (distributed, expired, rejected, uncollected or cancelled).
2. Prevent expired, rejected or unapproved food and recipients from entering the distribution process.
3. Prevent the same food from being promised to more than one recipient.
4. Show the status of every donation, pickup and delivery at any time.
5. Produce the three key reports listed in Section 10.10 correctly from the recorded data.
6. Handle all scenarios listed in Section 11 as described.

**The project will be considered successful if** all scenarios in Section 11 can be demonstrated and all reports in Section 10.10 give correct results using sample data.

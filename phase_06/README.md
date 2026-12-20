# Phase 6 – Food Rescue and Redistribution Management System

DBMS: MySQL

## Files
- `01_ddl.sql` – creates the database and 14 tables with integrity constraints.
- `02_sample_data.sql` – inserts the sample records.
- `03_verify.sql` – confirms table creation and checks inserted row counts.
- `04_data_dictionary.md` – documents tables, columns, types, meanings and constraints.

## Run order
1. Open MySQL Workbench or your MySQL client.
2. Run `01_ddl.sql` on a clean database environment.
3. Run `02_sample_data.sql`.
4. Run `03_verify.sql` and capture screenshots showing successful execution and row counts.

## Sample data row counts
- System_User: 12
- Food_Category: 15
- Organization: 48
- Volunteer: 40
- Vehicle: 20
- Donation: 120
- Donation_Item: 520
- Inspection: 465
- Claim: 203
- Claim_Item: 402
- Pickup: 200
- Delivery: 177
- Distribution: 164
- Audit_Log: 76

The largest table is `Donation_Item`, with 520 sample rows.

## Scope
This package is limited to Phase 6. It does not include views, triggers, stored procedures/functions, explicit performance indexes, CTEs, window functions, or Phase 7 analytical queries. Primary keys, UNIQUE constraints and foreign keys remain because they are part of the Phase 6 DDL requirements.

## Screenshot evidence
Screenshots must be captured after running the scripts in your own MySQL environment. Do not use screenshots of unexecuted SQL as execution proof.
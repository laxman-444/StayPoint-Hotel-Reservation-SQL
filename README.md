# StayPoint Hotel Reservation Analytics (SQL)

MySQL project analysing hotel bookings, guests, stays, rooms and staff.

**Author:** Laxman Thorwat

![ER diagram](images/er_diagram.png)

## How to run (MySQL Workbench)
1. `sql/01_schema.sql` creates the database (it drops an existing `staypoint_db`).
2. `sql/02_insert_data.sql` loads the data.
3. `sql/03_analysis_queries.sql` runs the analysis.
4. If loyalty tier shows the text `None`, set it to NULL in the `guests` table.

## Key findings
- Website and Mobile App bring about two thirds of bookings.
- About one in three stays ends in a no-show or cancellation.
- Booking demand grew from 2024 to 2026 (2026 data runs to 12 August).

# StayPoint Hotel Reservation Analytics

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue) ![Domain](https://img.shields.io/badge/Domain-Hospitality-green)

An end-to-end SQL analytics project that examines booking demand, guest behaviour, stay outcomes and staff and room utilisation for a multi-city hotel chain.

## Business Problem
StayPoint Hospitality wants to understand its booking demand and reduce bookings that end in a no-show or cancellation.

## Objectives
1. Analyse hotel booking demand
2. Understand guest booking behaviour
3. Evaluate stay performance
4. Assess staff and room performance
5. Identify booking and stay problems

## Dataset
| Table | Rows | Description |
|---|---|---|
| hotels | 25 | Hotel details and star rating |
| rooms | 600 | Room type, capacity and price |
| guests | 350 | Guest type and loyalty tier |
| bookings | 2,800 | Channel, nights and amount |
| stays | 3,200 | Status, dates and service requests |
| staff | 70 | Department and rating |

## ER Diagram
![ER diagram](images/er_diagram.png)

## Key Findings
| Area | Finding |
|---|---|
| Demand | Website and Mobile App bring about two thirds of bookings |
| Growth | Bookings per 30 days rose from 72.5 (2024) to 116.1 (2026, up to 12 August) |
| Stays | 66.16% checked out; 31.94% were no-show or cancelled |
| Rooms | 67.31% of stays got a room type different from the one requested |

## Recommendations
- Send confirmation reminders and test a small deposit, starting with Mobile App bookings.
- Review hotels with a problem rate above 37%.
- Investigate differences between requested and allotted room types.
- Close old in-progress stays and follow up bookings without a stay record.

## Repository Structure
```
sql/      schema, data load and analysis queries
data/     CSV datasets
images/   ER diagram
*.pptx    project presentation
```

## How to Run
1. Run `sql/01_schema.sql`. **It drops any existing `staypoint_db`.**
2. Run `sql/02_insert_data.sql`.
3. Set text `None` values to NULL:
   ```sql
   SET SQL_SAFE_UPDATES = 0;
   UPDATE guests SET loyalty_tier = NULL WHERE loyalty_tier = 'None';
   SET SQL_SAFE_UPDATES = 1;
   ```
4. Run `sql/03_analysis_queries.sql`.

## Skills Demonstrated
Database design, primary and foreign keys, joins, aggregation, subqueries, `CASE` expressions and business reporting.

## Author
**Laxman Thorwat** · [GitHub](https://github.com/laxman-444)

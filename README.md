# BikeStore Data Warehouse

SQL Server data warehouse built from 9 raw CSV files, with KPI views, stored procedures and scheduled snapshots.

## Database schema

![Database schema](Database%20relationships.png)

## What it does

- Loads 9 CSVs into a staging layer with BULK INSERT
- Cleans the data (TRY_CONVERT, NULLIF) and loads 9 core tables with foreign key constraints
- 8 views: store sales summary, top-selling products, inventory status, staff performance, regional trends, product costs, sales by category, inventory turnover by store
- 6 stored procedures: store KPI breakdown, low-stock items, year-over-year sales comparison, customer profile, plus two that log KPI and restock snapshots into history tables
- KPI queries: total revenue and AOV, rejection rate, inventory turnover, revenue by store, gross profit by category, sales by brand, staff revenue contribution
- The two logging procedures run on a schedule with SQL Server Agent jobs (set up in SSMS, not part of the script)

## Challenges solved

- Fixed a join fan-out that was double-counting revenue
- Corrected order-status filters so only completed orders (status 4) are counted

## Assumptions

- The source data has no cost column, so margins use an estimated cost of 70% of list price (view vw_ProductCosts)
- Order status 4 = completed, 3 = rejected

## Tech

SQL Server, T-SQL, SQL Server Agent

## Files

- project2final.sql: the full script (database, staging, core tables, views, procedures, KPIs, logging)
- data/: the 9 source CSV files (BikeStore sample dataset)
- Database relationships.png: schema diagram

## How to run

1. Open project2final.sql in SQL Server Management Studio
2. Find and replace C:\YOUR_FOLDER\ with the folder on your computer that contains the CSV files (SQL Server must be able to read that folder)
3. Run the whole script. Note: it drops and recreates a database called BikeStore
4. The example calls (the exec lines) and the KPI queries are in the second half of the script

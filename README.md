# Customer Account Analysis Pipeline

## Overview

This project demonstrates an end‑to‑end data pipeline for customer account analysis.  The goal is to ingest raw CSV files, cleanse and transform them, and load them into an Azure SQL Database using slowly changing dimension (SCD) logic.  The pipeline is implemented with **Azure Data Factory (ADF)**, **Azure Data Lake Storage (Gen2)** and **Azure SQL Database**, and follows a layered architecture (Bronze → Silver → Gold) to build an analytics‑ready data model.

## Data sources

The raw data consists of five CSV files from the AI Bank dataset: **accounts**, **customers**, **loan_payments**, **loans** and **transactions**.  These files are staged in a local folder and ingested into the Bronze layer of the data lake.  Each file holds transactional or reference information used to build a comprehensive view of customer activity.

## Architecture

The pipeline uses a standard medallion architecture:

* **Bronze layer (ingestion)** – A self‑hosted integration runtime copies the CSV files from a local folder into Azure Data Lake Storage Gen2.  A parameterised pipeline in ADF loops through the list of filenames and writes each to a `bronze` container.

* **Silver layer (cleaning and transformation)** – A set of ADF data flows removes nulls, filters invalid records, performs type conversions and aggregates records by unique identifier.  For example, the **accounts** flow casts the balance to a float, removes negative balances and deduplicates by `account_id`, while the **customers** flow concatenates address fields and filters out incomplete records.  Each cleaned table is written out as Delta/Parquet files in a `silver` container.

* **Gold layer (SCD logic)** – The transformed data is loaded into Azure SQL Database using SCD logic.  Fact‑like tables (**Accounts**, **LoanPayments** and **Transactions**) use **SCD Type 1**, overwriting existing records when data changes.  Dimension tables (**Customers** and **Loans**) use **SCD Type 2**, inserting new versions when data changes and marking previous versions inactive.  ADF orchestrates the upsert logic via lookup, conditional split and multiple sinks.

## Data flows

Each dataset has a dedicated transformation flow:

* **Accounts** – Convert `balance` to a float, remove negative balances, group by `account_id` and take the first values.  Load the results to `silver/accounts` as Delta.
* **Customers** – Concatenate `address`, `city`, `state` and `zip` into a `full_address`, filter out null keys, deduplicate by `customer_id` and write to `silver/customers` as Delta.
* **Loan payments** – Cast `payment_amount` to float, filter positive amounts, group by `payment_id` and write to Parquet/Delta.
* **Loans** – Cast `loan_amount` and `interest_rate` to floats, filter invalid records, group by `loan_id` and write to `silver/loans` as Delta.
* **Transactions** – Cast `transaction_amount` to a float, uppercase the type, filter positive amounts, deduplicate by `transaction_id` and write to `silver/transactions` as Delta.

## SCD logic

The Gold layer implements two types of slowly changing dimensions:

* **SCD Type 1** – Used for the `Accounts`, `LoanPayments` and `Transactions` tables.  When the hash of incoming data differs from the current record, the existing row is updated in place.  ADF uses a conditional split to separate inserts (new IDs) from updates (changed hash values) and writes to separate sinks.

* **SCD Type 2** – Used for the `Customers` and `Loans` tables to maintain historical versions.  Incoming records are compared to the current active record by hash.  If changes are detected, the existing record is marked inactive (`IsActive=0` and `EffectiveEndDate`/`UpdatedDate` set) and a new version is inserted with `IsActive=1` and a new hash key.  This allows queries to see both current and historical states.

## Schema

The target database schema, defined in `schema.sql`, includes tables for each dataset with primary keys, SCD attributes (`IsActive`, `CreatedDate`, `UpdatedDate`) and a `HashKey` used to detect changes.  The schema separates SCD Type 1 and Type 2 tables where appropriate.

## Challenges & lessons learned

Developing this pipeline surfaced several challenges:

* **Dynamic file handling** – Parameterised pipelines were needed to ingest multiple files without duplicating activities.
* **Schema inference and type conversions** – Setting manual schemas and casting data types prevented transformation errors.
* **Deduplication** – Proper grouping/aggregation logic was critical to avoid duplicate records.
* **SCD configuration** – Separating insert and update paths and using distinct sinks for each SCD type simplified the logic.

The resulting pipeline produces a clean, scalable and analytics‑ready dataset supporting downstream reporting and dashboarding.

## Project files

* `report.pdf` – Detailed project report describing each pipeline layer and step.
* `scd_screenshots.pdf` – Visual explanations of the SCD Type 1 and Type 2 logic used in the Gold layer.
* `schema.pdf` – SQL code used to create the target tables.
* `schema.sql` – Extracted SQL DDL statements for the target tables.

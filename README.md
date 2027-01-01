# Talend Medallion Data Warehouse

An end-to-end ETL pipeline built with **Talend Studio 8.0.1** and **Microsoft SQL Server** that ingests dummy e-commerce data, cleans and models it through **Bronze, Silver, and Gold** medallion layers, handles rejected rows and data-quality logging, applies **SCD Type 2** history to customers, supports an idempotent incremental load, and produces analytics-ready sales summaries in EGP.

> **Privacy and security note:** Sensitive data, credentials, server names, and local file paths have been altered or replaced with placeholders for privacy and security. Input files contain dummy data only. Set your own values in the `MedallionDW` context group before running.

## Stack

- Talend Studio 8.0.1 (Standard jobs)
- Microsoft SQL Server (database `medallion_dw_demo`, schemas `bronze` / `silver` / `gold`)
- FakerAPI (seeded REST call) for dummy customer names
- CSV input files (dummy data)

## Architecture

```mermaid
flowchart LR
    A[Transaction CSVs x10] --> B[Bronze_Data_Ingestion]
    C[customers_dim.csv] --> B
    D[currency_rates.csv] --> B
    E[FakerAPI seeded names] --> B
    F[Incremental transactions] --> B
    B --> G[(SQL Server bronze schema)]
    G --> H[Silver_Data_Transformation]
    I[customers_updated.csv] --> H
    H --> J[(SQL Server silver schema + SCD Type 2 + data_quality_log)]
    J --> K[Gold_Analytics_Model]
    K --> L[(gold.daily_sales_summary)]
    K --> M[(gold.monthly_sales_summary)]
    K --> N[(gold.top_10_customers)]
    O[Main_Medallion_Pipeline] -.runs in order.-> B
    O -.-> H
    O -.-> K
```

## Layers

- **Bronze — raw ingestion.** Loops over the 10 transaction files, checks schema compliance, writes rejected rows to CSV with error code/message and source file name, and loads accepted rows to `bronze.transactions`. The incremental file is loaded idempotently (`INSERT_IF_NOT_EXIST`). Customer dimension rows are enriched with seeded FakerAPI names into `bronze.customers`; currency rates land in `bronze.currency_rates`.
- **Silver — cleaned and conformed.** Deduplicates transactions, standardises currency values, splits accepted vs rejected (non-positive price/quantity) rows, trims and proper-cases customer names, forward-fills missing currency rates with a SQL window function (`LAST_VALUE ... IGNORE NULLS`), writes a `silver.data_quality_log`, and applies customer changes as **SCD Type 2** (`customer_sk`, `valid_from`, `valid_to`, `is_current`) via `tMSSqlSCD`.
- **Gold — analytics.** SQL CTEs convert amounts to EGP (EGP rate = 1, other currencies forward-filled) and build `gold.daily_sales_summary`, `gold.monthly_sales_summary`, and `gold.top_10_customers`.

## Jobs

| Job | Purpose | Documentation |
|---|---|---|
| `Main_Medallion_Pipeline` | Orchestrator: runs Bronze, Silver, Gold in order | [docs/jobs/Main_Medallion_Pipeline.md](docs/jobs/Main_Medallion_Pipeline.md) |
| `Bronze_Data_Ingestion` | File/API ingestion into the bronze schema with rejects | [docs/jobs/Bronze_Data_Ingestion.md](docs/jobs/Bronze_Data_Ingestion.md) |
| `Silver_Data_Transformation` | Cleaning, dedup, DQ log, SCD Type 2 | [docs/jobs/Silver_Data_Transformation.md](docs/jobs/Silver_Data_Transformation.md) |
| `Gold_Analytics_Model` | EGP sales aggregates | [docs/jobs/Gold_Analytics_Model.md](docs/jobs/Gold_Analytics_Model.md) |

## Requirements summary

Build a Bronze to Silver to Gold medallion pipeline for a regional e-commerce dataset: ingest 10 transaction CSVs containing known quality issues (mixed dates, invalid prices and quantities, malformed currency values, orphan customers, duplicates, whitespace and casing problems), a 500-row customer dimension enriched with names from a seeded fake-data API, and daily USD/AED to EGP exchange rates with gaps that must be forward-filled. Silver standardises and deduplicates the data and logs rejected or flagged rows. Gold reports daily and monthly sales and the top 10 customers, with all money converted to EGP. Extra features: SCD Type 2 customer history and an idempotent incremental transaction load.

## Repository layout

```text
talend-project/MedallionDataWarehouse/   Importable Talend project
data/input/                              Dummy input CSVs
data/output-examples/                    Small synthetic example outputs (headers + example rows)
docs/jobs/                               Per-job documentation with canvas screenshots
sql/                                     Example DDL derived from the job schemas
sql/custom-sql/                          Custom SQL embedded in the Talend components
```

## Custom SQL

The custom SQL statements inside the Talend components (for example the
`tDBInput_4` Microsoft SQL Server query in the Silver job that builds the
data-quality log, the forward-fill currency-rate query, the SCD Type 2 DDL,
and the three Gold aggregation CTEs) are extracted under
[sql/custom-sql/](sql/custom-sql/README.md), one file per component, so they
can be reviewed without opening Talend Studio. Bronze and Main contain no
custom SQL.

## Setup

1. Create a SQL Server database named `medallion_dw_demo` (or change `db_name` in the context) and run the scripts in `sql/` in order to create the `bronze`, `silver`, and `gold` schemas and tables. The DDL is an example derived from the job schemas; adjust types to your environment if needed.
2. Import the Talend items into Talend Studio 8.0.1. The project files live in
   `talend-project/MedallionDataWarehouse` (`talend.project`, `.settings/`,
   `process/`, `metadata/`, `context/`), kept in the original Studio export
   format: the import archive's root folder is `PROJ1`, matching the project
   technical label in `talend.project`, as Studio's own exports do.
   - **Import Items (recommended):** create or open a local project in Studio,
     then File > Import Items, choose **Select archive file** and select the
     import zip (`MedallionDataWarehouse-import-v2.zip`, root folder `PROJ1`),
     then select the jobs, context, and metadata items and finish. From a
     repository checkout, zip the contents of
     `talend-project/MedallionDataWarehouse` under a root folder named `PROJ1`
     first, or choose **Select root directory** and select the
     `MedallionDataWarehouse` folder itself.
3. Set your own environment values. The `MedallionDW` context group carries
   placeholders — `db_host` (`localhost`), `db_port` (`1433`), `db_name`
   (`medallion_dw_demo`), `db_user` (`demo_user`), `db_password` (`CHANGE_ME`
   — replace it) — and the database components and metadata connections carry
   the same placeholder values; update them for your SQL Server before running.
4. Keep the repository `data/` folder reachable from where Studio runs the job. Inputs are read from `data/input/...`; reject files are written to `data/output/...` (create that folder before running).
5. Internet access is needed for the seeded FakerAPI call in the Bronze job.

## Run order

Run **`Main_Medallion_Pipeline`** — it executes Bronze, then Silver, then Gold, calling each layer job in sequence. Each layer job can also be run on its own in the same order.

## Design decisions

- **Rejects are data, not failures.** Schema-noncompliant and invalid rows are captured to CSV with error details and source file name instead of aborting the load.
- **Idempotent incremental load.** The incremental transaction file inserts only new order IDs, so re-running it does not duplicate rows.
- **Forward-filled exchange rates.** Missing daily rates inherit the last known rate in SQL, in both Silver and Gold, so every transaction can be converted to EGP.
- **SCD Type 2 for customers.** Segment/region changes keep history with validity dates and a current-row flag instead of overwriting.
- **Context variables for environment settings.** Host, database, and credential placeholders live in the `MedallionDW` context group and component settings; no real credentials are stored in this repository.

## Limitations and future improvements

- The FakerAPI enrichment depends on an external service; a local reference file would make runs fully offline and reproducible.
- Rejected rows are written to files for manual review. A production version would store them in a quarantine table with the rejection reason and timestamp, so they can be fixed and replayed into the pipeline with tracking.
- Table creation is provided as example DDL; a migration tool would manage schema changes in a production setting.
- No scheduling, alerting, or CI is included; orchestration is the Talend main job only.

## License

Copyright (c) 2026 Abdelrhman Ashraf Mohamad. All rights reserved. This is a portfolio showcase for review and evaluation only — no permission to use, copy, modify, or distribute without prior written permission. See [LICENSE](LICENSE).

---

**Abdelrhman Mohamad** — Data Engineer | Qlik Talend Core Certified

[GitHub Profile](https://github.com/AbdEl-RhmanMohamad) · [LinkedIn](https://www.linkedin.com/in/abdelrhmanmohamad) · [Tableau Public](https://public.tableau.com/app/profile/abdelrhman.mohamad)

# AMDARI Ltd — Modern Data Pipeline
### Google Drive → Airbyte → Snowflake → dbt → BI Dashboard

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Architecture](#2-architecture)
3. [Prerequisites](#3-prerequisites)
4. [Week 1 — Project Kickoff & Data Understanding](#4-week-1--project-kickoff--data-understanding)
5. [Week 1 — Airbyte Source Configuration (Google Drive)](#5-week-1--airbyte-source-configuration-google-drive)
6. [Week 1 — Snowflake Destination Setup](#6-week-1--snowflake-destination-setup)
7. [Week 1 — Pipeline Validation (Extract & Load)](#7-week-1--pipeline-validation-extract--load)
8. [Week 1 — dbt Cloud Setup & Initialisation](#8-week-1--dbt-cloud-setup--initialisation)
9. [Week 2 — dbt Folder Structure & Project Configuration](#9-week-2--dbt-folder-structure--project-configuration)
10. [Week 2 — Silver Layer: Staging Models](#10-week-2--silver-layer-staging-models)
11. [Week 2 — Gold Layer: Analytical Models](#11-week-2--gold-layer-analytical-models)
12. [Week 2 — Data Quality Tests](#12-week-2--data-quality-tests)
13. [Week 2 — Documentation & Lineage](#13-week-2--documentation--lineage)
14. [Analytics Queries & Insights](#14-analytics-queries--insights)
15. [Common Errors & Fixes](#15-common-errors--fixes)
16. [Project Folder Structure](#16-project-folder-structure)

---

## 1. Project Overview

This project implements a modern data stack pipeline for AMDARI Ltd, ingesting raw retail transaction data from Google Drive, loading it into Snowflake via Airbyte, and transforming it using dbt Cloud into analytics-ready gold layer models.

| Layer | Tool | Purpose |
|-------|------|---------|
| Ingestion | Airbyte | Extract from Google Drive, load to Snowflake |
| Storage | Snowflake | Cloud data warehouse (Bronze → Silver → Gold) |
| Transformation | dbt Cloud | Data modelling, testing, documentation |
| Visualisation | BI Tool | Dashboard from gold layer tables |

**Data source:** Excel transaction records stored in Google Drive  
**Primary table:** `transactiona_records`  
**Primary key:** `transaction_id`

---

## 2. Architecture

```
Google Drive (Excel)
       │
       ▼
   [ Airbyte ]
   Source: Google Drive
   Destination: Snowflake
   Sync: Incremental | Append + Deduped
       │
       ▼
 Snowflake — BRONZE schema
   └── transactiona_records   ← raw, as-loaded by Airbyte
       │
       ▼  (dbt — silver layer)
 Snowflake — SILVER schema
   └── stg_transactions       ← cleaned, typed, standardised
       │
       ▼  (dbt — gold layer)
 Snowflake — GOLD schema
   ├── fct_transactions       ← fact table
   ├── dim_products           ← product dimension
   └── agg_revenue_by_store   ← monthly revenue aggregate
       │
       ▼
   [ BI Tool ]
   Dashboard: Revenue, Transactions, Products
```

---

## 3. Prerequisites

Before starting, ensure you have access to the following:

- Google account with access to the source Google Drive folder
- [Airbyte Cloud](https://cloud.airbyte.com) or self-managed Airbyte instance
- [Snowflake account](https://app.snowflake.com)
- [dbt Cloud account](https://cloud.getdbt.com)
- GitHub repository dedicated to this dbt project
- BI tool (Metabase, Power BI, or Looker)

---

## 4. Week 1 — Project Kickoff & Data Understanding

### Objectives
- Understand the source data structure
- Identify key business fields
- Design the architectural workflow

### Key business fields identified

| Column | Type | Description |
|--------|------|-------------|
| `transaction_id` | Integer | Primary key |
| `store_id` | Integer | Store identifier |
| `product_id` | Integer | Product identifier |
| `customer_id` | String | Customer identifier |
| `product_name` | String | Name of product sold |
| `category` | String | Product category |
| `quantity` | Integer | Units sold |
| `unit_price` | Float | Price per unit |
| `total_amount` | Float | Total transaction value |
| `payment_method` | String | Payment type (CASH, CARD, etc.) |
| `transaction_timestamp` | Timestamp | Date and time of transaction |

---

## 5. Week 1 — Airbyte Source Configuration (Google Drive)

### Steps

1. Sign in to Airbyte (Cloud or self-managed)
2. Navigate to **Sources** → **Add new source** → select **Google Drive**
3. Configure the source:
   - **Folder URL:** paste the shared Google Drive folder URL
   - **Stream definition:** Excel
   - **File pattern:** match the filename pattern of your Excel files
4. Set authentication:
   - **Self-managed Airbyte:** Service Account (JSON key)
   - **Airbyte Cloud:** Google OAuth
5. Click **Test connection** and confirm it passes

### Expected outcome
Verified source connection to Google Drive with streams detected.

---

## 6. Week 1 — Snowflake Destination Setup

### Steps

1. Sign up or log in at [app.snowflake.com](https://app.snowflake.com)
2. Navigate to your **Profile Icon** → **Account Details** and note:
   - Account identifier (e.g. `xyz12345.eu-west-1`)
3. In Airbyte, navigate to **Destinations** → **Add new destination** → select **Snowflake**
4. Configure the destination:

| Field | Value |
|-------|-------|
| Host | `<account_identifier>.snowflakecomputing.com` |
| Role | e.g. `ACCOUNTADMIN` or a dedicated role |
| Warehouse | e.g. `COMPUTE_WH` |
| Database | e.g. `AMDARI_DB` |
| Schema | `bronze` |
| Username | Your Snowflake username |
| Password | Your Snowflake password |

5. Click **Test connection** and confirm it passes

### Expected outcome
Verified destination connection to Snowflake `bronze` schema.

---

## 7. Week 1 — Pipeline Validation (Extract & Load)

### Steps

1. In Airbyte, navigate to **Connections** → **New connection**
2. Select the Google Drive source and Snowflake destination configured above
3. Configure sync settings:
   - **Sync mode:** `Incremental | Append + Deduped`
   - **Primary key:** `transaction_id`
4. Click **Set up connection**
5. Trigger a manual sync and monitor progress
6. In Snowflake, verify the table was created:

```sql
select count(*) from AMDARI_DB.bronze.transactiona_records;
```

### Expected outcome
`transactiona_records` table exists in `AMDARI_DB.bronze` with matching row count to the source Excel file.

---

## 8. Week 1 — dbt Cloud Setup & Initialisation

### Steps

1. Sign up at [getdbt.com/signup](https://www.getdbt.com/signup) — select **Developer** account
2. Create a **new project**
3. Select **Snowflake** as the warehouse connection type and configure using the same credentials as above
4. Test the connection
5. Connect a **GitHub repository** (existing or newly created) dedicated to this project
6. Initialise the project — dbt will scaffold the default folder structure

---

## 9. Week 2 — dbt Folder Structure & Project Configuration

### `dbt_project.yml`

Update the project file to define models, schemas, and materialisation types:

```yaml
name: 'my_new_project'
version: '1.0.0'

profile: 'my_new_project'

model-paths: ["models"]
test-paths: ["tests"]
seed-paths: ["seeds"]
macro-paths: ["macros"]

models:
  my_new_project:
    silver:
      +materialized: view
      +schema: silver
    gold:
      +materialized: table
      +schema: gold
      facts:
        +materialized: table
      dimensions:
        +materialized: table
      aggregates:
        +materialized: table
```

### Folder structure to create

```
models/
├── silver/
│   ├── schema.yml
│   └── stg_transactions.sql
└── gold/
    ├── schema.yml
    ├── facts/
    │   └── fct_transactions.sql
    ├── dimensions/
    │   └── dim_products.sql
    └── aggregates/
        └── agg_revenue_by_store.sql
```

---

## 10. Week 2 — Silver Layer: Staging Models

The silver layer cleans, types, and standardises raw bronze data. No business logic is applied here.

### `models/silver/schema.yml`

```yaml
version: 2

sources:
  - name: bronze
    database: AMDARI_DB
    schema: bronze
    tables:
      - name: transactiona_records

models:
  - name: stg_transactions
    description: "Cleaned and typed transactions from the bronze layer."
    columns:
      - name: transaction_id
        description: "Primary key — unique per transaction."
        data_tests:
          - unique
          - not_null
      - name: amount
        description: "Transaction value in the original currency."
        data_tests:
          - not_null
      - name: payment_method
        description: "Normalised to uppercase: CASH, CARD, ONLINE, MOBILE."
        data_tests:
          - not_null
          - accepted_values:
              arguments:
                values:
                  - CASH
                  - CARD
                  - ONLINE
                  - MOBILE
```

### `models/silver/stg_transactions.sql`

```sql
with 

source as (

    select * from {{ source('bronze', 'transactiona_records') }}

),

renamed as (

    select
        -- airbyte metadata (unchanged)
        _airbyte_raw_id,
        _airbyte_extracted_at,
        _airbyte_meta,
        _airbyte_generation_id,
        _ab_source_file_url,
        _ab_source_file_last_modified,

        -- dimensions (unchanged)
        category,
        customer_id,
        product_name,
        upper(trim(payment_method))                                     as payment_method,

        -- keys (string → integer)
        try_cast(transaction_id as int)                                 as transaction_id,
        try_cast(store_id as int)                                       as store_id,
        try_cast(product_id as int)                                     as product_id,

        -- measures (string → numeric)
        try_cast(quantity as int)                                       as quantity,
        try_cast(unit_price as float)                                   as unit_price,
        try_cast(total_amount as float)                                 as total_amount,

        -- timestamp: parse DD/MM/YYYY HH:MM string explicitly
        try_to_timestamp(transaction_timestamp, 'DD/MM/YYYY HH24:MI')  as transaction_timestamp

    from source

    where try_cast(transaction_id as int) is not null

)

select * from renamed
```

> **Why `TRY_CAST` and `TRY_TO_TIMESTAMP`?**  
> These return `NULL` on unparseable values instead of throwing a hard error, allowing good rows to flow through while bad rows are filtered or flagged downstream.

> **Why `DD/MM/YYYY HH24:MI` format mask?**  
> The source timestamp column arrives as a string in the format `25/01/2026 20:46`. Snowflake cannot auto-detect this format, so it must be declared explicitly.

---

## 11. Week 2 — Gold Layer: Analytical Models

Gold layer models are BI-ready, fully typed, and tested. They reference silver models using `{{ ref() }}`.

### `models/gold/facts/fct_transactions.sql`

```sql
with stg as (

    select * from {{ ref('stg_transactions') }}

)

select
    transaction_id,
    store_id,
    product_id,
    customer_id,
    transaction_timestamp,
    quantity,
    unit_price,
    total_amount,
    payment_method,
    category

from stg

where transaction_id is not null
```

### `models/gold/dimensions/dim_products.sql`

```sql
with stg as (

    select * from {{ ref('stg_transactions') }}

),

deduped as (

    select distinct
        product_id,
        product_name,
        category

    from stg

    where product_id is not null

)

select * from deduped
```

### `models/gold/aggregates/agg_revenue_by_store.sql`

```sql
with fct as (

    select * from {{ ref('fct_transactions') }}

)

select
    store_id,
    date_trunc('month', transaction_timestamp)  as revenue_month,
    count(transaction_id)                       as total_transactions,
    sum(quantity)                               as total_units_sold,
    round(sum(total_amount), 2)                 as total_revenue,
    round(avg(total_amount), 2)                 as avg_transaction_value

from fct

group by 1, 2
order by 1, 2
```

---

## 12. Week 2 — Data Quality Tests

### `models/gold/schema.yml`

```yaml
version: 2

models:
  - name: fct_transactions
    description: "Fact table of all transactions. One row per transaction."
    columns:
      - name: transaction_id
        description: "Primary key."
        data_tests:
          - unique
          - not_null
      - name: store_id
        data_tests:
          - not_null
      - name: product_id
        data_tests:
          - not_null
      - name: customer_id
        data_tests:
          - not_null
      - name: total_amount
        data_tests:
          - not_null
      - name: payment_method
        data_tests:
          - not_null
          - accepted_values:
              arguments:
                values:
                  - CASH
                  - CARD
                  - ONLINE
                  - MOBILE

  - name: dim_products
    description: "Dimension table of unique products."
    columns:
      - name: product_id
        data_tests:
          - unique
          - not_null
      - name: product_name
        data_tests:
          - not_null
      - name: category
        data_tests:
          - not_null

  - name: agg_revenue_by_store
    description: "Monthly revenue aggregated by store."
    columns:
      - name: store_id
        data_tests:
          - not_null
      - name: revenue_month
        data_tests:
          - not_null
      - name: total_revenue
        data_tests:
          - not_null
```

### Running tests

```bash
# Test silver layer only
dbt test --select silver

# Test gold layer only
dbt test --select gold

# Test everything
dbt test
```

> **Note on `accepted_values` syntax (dbt 1.8+)**  
> The `values` list must be nested under `arguments`. Using bare `values` at the top level triggers deprecation warning `MissingArgumentsPropertyInGenericTestDeprecation`.

---

## 13. Week 2 — Documentation & Lineage

```bash
# Generate the documentation site
dbt docs generate

# Preview locally (dbt Core)
dbt docs serve

# In dbt Cloud — click "Documentation" in the top nav after generating
```

The lineage DAG should show:

```
bronze.transactiona_records
        │
        ▼
  stg_transactions
        │
   ┌────┴────┐
   ▼         ▼
fct_transactions   dim_products
   │
   ▼
agg_revenue_by_store
```

---

## 14. Analytics Queries & Insights

Run these directly in Snowflake against the gold schema to validate data and surface business insights.

### Overall revenue summary
```sql
select
    count(transaction_id)       as total_transactions,
    round(sum(total_amount), 2) as total_revenue,
    round(avg(total_amount), 2) as avg_order_value,
    sum(quantity)               as total_units_sold
from AMDARI_DB.gold.fct_transactions;
```

### Revenue by store
```sql
select
    store_id,
    count(transaction_id)       as total_transactions,
    round(sum(total_amount), 2) as total_revenue
from AMDARI_DB.gold.fct_transactions
group by store_id
order by total_revenue desc;
```

### Revenue by product category
```sql
select
    category,
    count(transaction_id)       as total_transactions,
    round(sum(total_amount), 2) as total_revenue,
    round(avg(unit_price), 2)   as avg_unit_price
from AMDARI_DB.gold.fct_transactions
group by category
order by total_revenue desc;
```

### Monthly revenue trend
```sql
select
    date_trunc('month', transaction_timestamp)  as month,
    round(sum(total_amount), 2)                 as monthly_revenue,
    count(transaction_id)                       as transaction_count
from AMDARI_DB.gold.fct_transactions
group by 1
order by 1;
```

### Top 10 products by revenue
```sql
select
    f.product_id,
    p.product_name,
    p.category,
    round(sum(f.total_amount), 2)   as total_revenue,
    sum(f.quantity)                 as total_units_sold
from AMDARI_DB.gold.fct_transactions f
left join AMDARI_DB.gold.dim_products p
    on f.product_id = p.product_id
group by 1, 2, 3
order by total_revenue desc
limit 10;
```

### Payment method breakdown
```sql
select
    payment_method,
    count(transaction_id)           as total_transactions,
    round(sum(total_amount), 2)     as total_revenue,
    round(avg(total_amount), 2)     as avg_transaction_value
from AMDARI_DB.gold.fct_transactions
group by payment_method
order by total_revenue desc;
```

---

## 15. Common Errors & Fixes

### Error: `dbt102` — Deprecated test arguments

**Message:**
```
Error dbt102: Deprecated test arguments: ["values"] at top-level detected.
```

**Cause:** Using bare `values` on `accepted_values` test — deprecated in dbt 1.8+.

**Fix:** Nest `values` under `arguments`:
```yaml
# incorrect
- accepted_values:
    values:
      - CASH

# correct
- accepted_values:
    arguments:
      values:
        - CASH
```

---

### Error: Snowflake timestamp not recognised

**Message:**
```
Timestamp '25/01/2026 20:46' is not recognized
```

**Cause:** `transaction_timestamp` is stored as a string in `DD/MM/YYYY HH:MM` format. Snowflake cannot auto-detect this non-standard format.

**Fix:** Use `TRY_TO_TIMESTAMP` with an explicit format mask in `stg_transactions.sql`:
```sql
try_to_timestamp(transaction_timestamp, 'DD/MM/YYYY HH24:MI') as transaction_timestamp
```

---

### Error: `CAST` failing on non-numeric strings

**Cause:** Plain `CAST` throws a hard error if any row contains an unparseable value (e.g. empty string, `"N/A"`).

**Fix:** Use `TRY_CAST` instead — returns `NULL` for bad values rather than killing the run:
```sql
try_cast(transaction_id as int) as transaction_id
```

---

## 16. Project Folder Structure

```
my_new_project/
│
├── dbt_project.yml                         # project config, materialisation settings
├── packages.yml                            # dbt package dependencies
├── README.md                               # this file
│
├── models/
│   ├── silver/
│   │   ├── schema.yml                      # source declaration + staging model docs & tests
│   │   └── stg_transactions.sql            # staging model: cleaned, typed transactions
│   │
│   └── gold/
│       ├── schema.yml                      # gold model docs & tests
│       ├── facts/
│       │   └── fct_transactions.sql        # one row per transaction
│       ├── dimensions/
│       │   └── dim_products.sql            # unique products dimension
│       └── aggregates/
│           └── agg_revenue_by_store.sql    # monthly revenue by store
│
├── tests/                                  # singular (custom SQL) tests
├── macros/                                 # custom Jinja macros
├── seeds/                                  # static reference CSV files
└── target/                                 # compiled SQL output (git-ignored)
```

---

*Generated for AMDARI Ltd — Modern Data Stack Project*  
*Stack: Airbyte · Snowflake · dbt Cloud*
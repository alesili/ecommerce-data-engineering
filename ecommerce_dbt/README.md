# E-commerce Transaction Data Pipeline

## Project Overview

An end-to-end data engineering project that transforms over one million raw retail transaction records into structured, validated analytical tables using Python, DuckDB, SQL, and dbt.

The pipeline investigates data quality, applies documented business rules, and creates a fact table and descriptive dimensions to support business analysis.

## Business Questions

The resulting data model supports analysis of questions such as:

1. **Transaction trends:** How do recorded transaction amounts change over time and across countries?
2. **Product performance:** Which product codes have the highest transaction quantities and amounts?
3. **Invoice analysis:** How are invoices distributed across sales, credit notes, and other adjustments?
4. **Transaction categories:** What amounts are associated with shipping, discounts, marketplace fees, and other adjustments?
5. **Customer activity:** How much transaction activity can be attributed to identified customers, and how many records have missing customer identifiers?

These are analytical questions the model enables. The project does not claim to have established accounting revenue or product profitability.

## Project Results

| Metric | Result |
|---|---:|
| Raw records ingested | 1,067,371 |
| Overlapping invoices identified | 1,088 |
| Records after overlap resolution | 1,044,848 |
| Final fact table rows | 1,044,848 |
| Distinct invoices | 53,628 |
| Product codes | 5,304 |
| Customer identifiers | 5,942 |
| Calendar dates | 739 |
| Python ingestion tests | 17 passed |
| dbt build resources | 34 passed |

The latest full dbt build completed successfully: 9 models and 25 data tests passed, with zero warnings and zero errors.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data ingestion and initial validation |
| pandas / openpyxl | Excel data processing |
| DuckDB | Local analytical database |
| SQL | Data transformation and analysis |
| dbt Core | Transformation management and testing |
| dbt-duckdb | dbt integration with DuckDB |
| pytest | Python tests |
| Git / GitHub | Version control |

## Data Pipeline Architecture

**Data flow:**

Excel source → Python ingestion → DuckDB raw table → dbt transformations → Analytical data model.

### Model lineage

```mermaid
flowchart TD
    A["Online Retail II Excel"] --> B["Python Ingestion"]
    B --> C["DuckDB: retail_raw"]
    C --> D["stg_retail"]
    D --> E["int_retail_source_overlap_resolved"]
    E --> F["int_invoices_classified"]
    E --> G["int_retail_enriched"]
    F --> G
    G --> H["int_retail_line_classified"]
    H --> I["fct_retail_transactions"]
    G --> J["dim_product"]
    G --> K["dim_customer"]
    L["dim_date<br/>Generated independently"]

```

The final analytical model consists of one fact table and three dimensions, forming a star schema.

### Transformation layers

| Layer | Purpose |
|---|---|
| Staging | Standardizes source column names, data types, and text formatting. |
| Intermediate | Resolves overlapping invoices, enriches transaction lines, and applies invoice and line classifications. |
| Marts | Produces the final fact table and descriptive dimensions for analysis. |

### Final data models

**Fact table**

`fct_retail_transactions`

One row per transaction line. Contains invoice, product, customer and date information, quantities, unit prices, classifications, and calculated transaction-line amounts.

**Dimension tables**

| Model | Purpose | Grain |
|---|---|---|
| `dim_product` | Product identifiers and representative descriptions | One row per stock code |
| `dim_customer` | Available customer identifiers | One row per customer |
| `dim_date` | Calendar attributes for time-based analysis | One row per calendar date |

The fact table connects to the dimensions through product, customer, and date identifiers. The date dimension is generated independently and joined to the fact table using the transaction date.

## Key Data Engineering Decisions

The source data contained missing values, negative quantities, repeated records, and overlapping invoices. These issues were investigated before building the analytical models.

The most important decisions were:

**1. Overlapping invoices**

A total of 1,088 invoices appeared in both Excel worksheets. Their transaction lines matched exactly.

The `Year 2010-2011` worksheet was retained for overlapping invoices, while non-overlapping invoices were preserved from their respective worksheets. This reduced the dataset from 1,067,371 to 1,044,848 rows.

**2. Missing customer identifiers**

Transactions with missing Customer IDs were retained. No identifiers were invented, and unknown customers remain NULL in the fact table.

**3. Repeated transaction records**

Identical-looking transaction lines were not automatically deleted because the source does not provide a unique transaction-line identifier to distinguish legitimate repeated records from accidental duplicates.

**4. Invoice and line classification**

Invoice classification and transaction-line classification were implemented separately because one invoice can contain multiple transaction lines.

**5. Product identification**

Stock codes were used as the available product identifiers. Product descriptions were not treated as unique identifiers because they can vary or be missing.

**6. Transaction amounts**

The fact table calculates:

`line_amount = quantity * unit_price`

This represents a calculated transaction-line amount, not necessarily recognized revenue or net sales. The dataset also contains credit notes and other adjustments.

Transaction categories such as shipping charges, discounts, marketplace fees, and bad debt adjustments are provisional classifications based on source codes and descriptions, not confirmed accounting treatments.

For more detailed profiling and data-retention decisions, see the [Data Quality Report](../docs/data_quality_report.md).

## Data Quality and Validation

Automated dbt tests and additional SQL checks were used to validate the final data model.

Validation covers:

- Unique and non-null product, customer, and date identifiers.
- Valid invoice and transaction-line classifications.
- Non-null calculated transaction amounts.
- Matching fact-table records to product and date dimensions.
- Matching known customer identifiers to the customer dimension.

Additional relationship checks confirmed:

| Validation | Result |
|---|---:|
| Duplicate dates in `dim_date` | 0 |
| Unmatched transaction dates | 0 |
| Unmatched product identifiers | 0 |
| Unmatched known customer identifiers | 0 |

**Latest full dbt build:**

- 34 passed.
- 0 warnings.
- 0 errors.

The 34 successful resources consist of 9 models and 25 data tests. Passing tests validate the specific rules being tested, but do not independently prove that every business classification is correct.

## Example Business Analysis

The final model can be used to investigate transaction amounts by country and month.

Example SQL:

```sql
SELECT
    d.year,
    d.month,
    f.country,
    ROUND(SUM(f.line_amount), 2) AS total_line_amount
FROM main.fct_retail_transactions AS f
JOIN main.dim_date AS d
    ON CAST(f.invoice_timestamp AS DATE) = d.date_day
GROUP BY
    d.year,
    d.month,
    f.country
ORDER BY
    total_line_amount DESC
LIMIT 10;
```

This query joins the transaction fact table to the date dimension and returns the ten country-month combinations with the highest recorded transaction-line amounts.

The measure is called `total_line_amount` rather than revenue because the underlying data includes different transaction types and adjustments.

## Getting Started

### Prerequisites

Python and the dependencies listed in the repository's root `requirements.txt` file are required.

### 1. Clone the repository

```bash
git clone https://github.com/alesili/ecommerce-data-engineering.git

cd ecommerce-data-engineering
```

### 2. Create and activate a virtual environment

```bash
python -m venv .venv

source .venv/bin/activate
```

On Windows:

```bash
.venv\Scripts\activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Download the dataset

Download the Online Retail II Excel workbook from the [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii).

Place the file at:

```text
data/raw/online_retail_II.xlsx
```

### 5. Run data ingestion

From the repository root:

```bash
python src/ingestion/load_data.py
```

This script extracts both worksheets, validates the source structure, loads the records into DuckDB, and verifies the resulting table.

The database is created at:

```text
data/warehouse/ecommerce.duckdb
```

The raw table is `main.retail_raw`.

The ingestion script stops if the target table already exists, to prevent accidental overwriting.

### 6. Configure dbt

### 6. Configure dbt

Create a local dbt profile in:

`~/.dbt/profiles.yml`

The profile name must match the `profile` setting in `dbt_project.yml`.

Example configuration:

```yaml
ecommerce_dbt:
  target: dev

  outputs:
    dev:
      type: duckdb
      path: /absolute/path/to/ecommerce.duckdb
      threads: 1
```

Replace the database path with the location of your local DuckDB database.

The profile file is stored locally and should not be committed to GitHub.

### 7. Run dbt

From the repository root:

```bash
cd ecommerce_dbt
```

Check the configuration:

```bash
dbt debug
```

Build the models and execute their associated tests:

```bash
dbt build
```

Generate and serve dbt documentation:

```bash
dbt docs generate
dbt docs serve
```

## Project Structure

```text
ecommerce-data-engineering/
|
├── data/
│   ├── raw/
│   └── warehouse/
|
├── src/
│   └── ingestion/
|
├── ecommerce_dbt/
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   ├── marts/
│   │   └── schema.yml
│   ├── dbt_project.yml
│   └── README.md
|
├── tests/
├── docs/
│   └── data_quality_report.md
├── requirements.txt
├── .gitignore
└── README.md
```

Raw source data, local DuckDB databases, virtual environments, and generated dbt files are excluded from version control.

## References

- [Online Retail II – UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
- [dbt Documentation](https://docs.getdbt.com/docs/introduction)
- [DuckDB Documentation](https://duckdb.org/docs/)
- [Data Quality Report](../docs/data_quality_report.md)
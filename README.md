# E-commerce Data Engineering Pipeline

An end-to-end data engineering project that transforms over one million raw retail transaction records into structured, validated analytical data using Python, DuckDB, SQL, and dbt.

The project focuses on data ingestion, data quality investigation, SQL transformations, dimensional modeling, and reliable data validation.

## Business Questions

The resulting data model supports analysis of questions such as:

- How do transaction amounts change over time and across countries?
- Which product codes have the highest recorded quantities and transaction amounts?
- How are invoices distributed across sales, credit notes, and adjustments?
- What amounts are associated with shipping charges, discounts, and other transaction categories?
- How much transaction activity can be attributed to identified customers?

These are analytical questions the data model enables, rather than claims that a complete business dashboard has already been developed.

## Project Results

| Metric | Result |
|---|---:|
| Original raw records | 1,067,371 |
| Overlapping invoices identified | 1,088 |
| Records after overlap resolution | 1,044,848 |
| Final fact table rows | 1,044,848 |
| Product codes | 5,304 |
| Customer identifiers | 5,942 |
| Python ingestion tests | 17 passed |
| dbt build resources | 34 passed |

The latest full dbt build included 9 models and 25 data tests, with zero warnings and zero errors.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data ingestion and validation |
| pandas / openpyxl | Excel data processing |
| DuckDB | Local analytical database |
| SQL | Data transformation and analysis |
| dbt Core | Transformation management and testing |
| pytest | Python ingestion tests |
| Docker | Reproducible application environment |
| GitHub Actions | Automated continuous integration |
| Git / GitHub | Version control and project hosting |

## Data Pipeline

The pipeline follows this flow:

```text
Online Retail II Excel Dataset
              |
              v
       Python Ingestion
              |
              v
      DuckDB Raw Table
              |
              v
       dbt Transformations
              |
              v
       Analytical Data Model
              |
        +-----+-----+
        |           |
        v           v
   Fact Table   Dimensions
                   |
             Product, Customer,
                  and Date
```

The final analytical model consists of one transaction-line fact table and three dimensions, forming a star schema.

## Key Engineering Decisions

The source data contained overlapping invoices, missing customer identifiers, repeated transaction records, and unusual transaction values.

Important decisions included:

- Resolving 1,088 overlapping invoices by retaining the matching records from the later worksheet.
- Preserving missing Customer IDs rather than inventing identifiers.
- Retaining repeated transaction lines when they could not be confirmed as accidental duplicates.
- Separating invoice-level classification from individual transaction-line classification.
- Using stock codes as product identifiers rather than treating descriptions as unique.
- Distinguishing calculated transaction amounts from recognized accounting revenue.

Transaction categories are provisional where the original source does not establish their formal accounting treatment.

## Documentation

Further details are available in the project documentation:

- [dbt Transformation Project](ecommerce_dbt/README.md) – architecture, models, business logic, testing, example SQL, and setup instructions.
- [Data Quality Report](docs/data_quality_report.md) – source data profiling, ingestion validation, data quality findings, and data retention decisions.

## Dataset

**Online Retail II – UCI Machine Learning Repository**

[Access the dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

The dataset contains historical retail transactions from December 2009 to December 2011.

Citation: Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D.

## Getting Started

### Run with Docker

**Prerequisites:**

- Docker Desktop installed and running.
- The Online Retail II Excel dataset downloaded from the [UCI repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii).

Place the extracted workbook at:

`data/raw/online_retail_II.xlsx`

From the project root, run the following commands.

**1. Create the output directory**

```bash
mkdir -p data/warehouse/docker
```

**2. Build the Docker image**

```bash
docker build -t ecommerce-data-pipeline:latest .
```

**3. Run the complete pipeline**

```bash
docker run --rm \
  -v "$PWD/data/raw:/app/data/raw:ro" \
  -v "$PWD/data/warehouse/docker:/app/data/warehouse" \
  ecommerce-data-pipeline:latest
```

The container runs Python ingestion followed by dbt transformations and data tests.

The resulting DuckDB database is saved locally at:

`data/warehouse/docker/ecommerce.duckdb`

The raw dataset is mounted read-only. The generated database persists outside the container.

**Running the pipeline again**

The ingestion script prevents overwriting an existing `retail_raw` table. For a fresh run, use a new empty output directory or remove the previous database after confirming you no longer need it.

### Run locally without Docker

For a local Python and dbt setup, see the [dbt project README](ecommerce_dbt/README.md).

## Project Scope and Limitations

- Customer-level analysis is limited by missing Customer IDs.
- Product descriptions are not guaranteed to represent unique physical products.
- Transaction categories are based on source information and provisional business rules.
- Calculated transaction amounts have not been reconciled to formal accounting revenue.

The project prioritizes preserving source information, documenting assumptions, and making transformations testable and reproducible.

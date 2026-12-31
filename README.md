# E-commerce Data Engineering & Analytics

An end-to-end data engineering and analytics project that transforms over one million raw retail transaction records into structured, validated analytical data and business insights.

Built with Python, DuckDB, SQL, and dbt, the project covers data ingestion, data quality investigation, dimensional modeling, automated testing, and business-focused analysis.

The resulting data platform supports reproducible analytical workflows, customer and market performance analysis, and interactive Tableau dashboards.

## Business Questions

The analytical models and dashboards explore five key business areas:

- **Product performance:** Which products generate the largest share of recorded sales, and how concentrated is demand?
- **Sales trends:** How do transaction amounts and product demand change over time and across markets?
- **Customer concentration:** How dependent are individual markets on a small number of customers?
- **Market risk:** Which countries show the highest customer dependency, and where is customer diversification most needed?
- **Customer portfolio changes:** Which products and customers contribute to market growth, retention, or decline?

## Project Results

| Metric | Result |
|---|---:|
| Original raw records | 1,067,371 |
| Overlapping invoices identified | 1,088 |
| Records after overlap resolution | 1,044,848 |
| Final fact table rows | 1,044,848 |
| Product codes | 5,304 |
| Customer identifiers | 5,942 |
| dbt models | 10 |
| dbt tests | 39 passed |
| Python ingestion tests | 17 passed |

The project also includes:

- 18 SQL analytical queries and additional market-specific analyses.
- Customer concentration and market dependency risk analysis.
- Country-level case studies covering the Netherlands, Australia, and EIRE.
- A Tableau business overview dashboard and a customer concentration and market risk dashboard.

The latest dbt build completed successfully, with all 39 tests passing.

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

```mermaid
flowchart TD
    A["UCI Online Retail II Dataset"]
    B["Docker Pipeline"]
    C["Download and Extract Dataset"]
    D["Python Ingestion"]
    E[("DuckDB: retail_raw")]
    F["dbt Staging Models"]
    G["dbt Intermediate Models"]
    H["dbt Mart Models"]
    I["Fact: fct_retail_transactions"]
    J["Dimensions: Product, Customer, Date"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
    H --> J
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

## Documentation & Business Analysis

### Engineering Documentation

- [dbt Transformation Project](ecommerce_dbt/README.md) – architecture, models, business logic, testing, and setup instructions.
- [Data Quality Report](docs/data_quality_report.md) – source data profiling, ingestion validation, and data quality findings.

### Business Analysis

- [Customer Concentration & Market Risk Report](docs/analytics/customer_concentration_market_risk_report.md) – customer dependency across international markets and business recommendations.
- [Netherlands Customer Case Study](docs/analytics/netherlands_customer_case_study.md)
- [Australia Customer Case Study](docs/analytics/australia_customer_case_study.md)
- [EIRE Customer Case Study](docs/analytics/eire_customer_case_study.md)

## Tableau Dashboard

### International Market Performance – Business Overview

An interactive dashboard providing an overview of international retail performance, including sales distribution across markets, product performance, and key business metrics.

![International Market Performance – Business Overview](docs/images/business_overview.png)

[Download the Tableau Packaged Workbook](tableau/international_market_performance.twbx)

### Business Analysis

- [Customer Concentration & Market Risk Report](docs/analytics/customer_concentration_market_risk_report.md) – comparison of customer dependency across international markets, risk findings, and business recommendations.
- [Netherlands Customer Case Study](docs/analytics/netherlands_customer_case_study.md) – customer concentration and market performance.
- [Australia Customer Case Study](docs/analytics/australia_customer_case_study.md) – customer dependency and transaction analysis.
- [EIRE Customer Case Study](docs/analytics/eire_customer_case_study.md) – customer concentration and monthly sales trends.
  
## Tableau Dashboard

### International Market Performance – Business Overview

An interactive dashboard providing an overview of international retail performance, including sales distribution across markets, product performance, and key business metrics.

The customer concentration and market dependency analysis is documented separately through SQL queries, analytical exports, and country-level case studies.

The packaged Tableau workbook is available here:

[Download the Tableau Packaged Workbook](tableau/international_market_performance.twbx)

![International Market Performance – Business Overview](docs/images/business_overview.png)

## Dataset

**Online Retail II – UCI Machine Learning Repository**

[Access the dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

The dataset contains historical retail transactions from December 2009 to December 2011.

Citation: Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D.

## Getting Started

### Run with Docker

**Prerequisites:**

- Docker Desktop installed and running.

The pipeline automatically downloads the Online Retail II dataset from the UCI repository.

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
  -v "$PWD/data/warehouse/docker:/app/data/warehouse" \
  ecommerce-data-pipeline:latest
```

The container runs the following steps:

1. Downloads and extracts the source dataset.
2. Runs Python ingestion and loads the raw data into DuckDB.
3. Executes dbt transformations.
4. Runs dbt data tests.

The resulting DuckDB database is saved locally at:

`data/warehouse/docker/ecommerce.duckdb`

The database persists outside the container, while the container itself is removed after execution.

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

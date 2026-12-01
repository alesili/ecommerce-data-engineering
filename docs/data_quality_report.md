# Data Quality Report

## 1. Project Overview

Dataset: Online Retail II

Database: DuckDB

Raw table: retail_raw

Total records: 1,067,371

Source: Two Excel worksheets (2009–2010 and 2010–2011)


## 2. Source Data

The dataset contains online retail transactions from two periods:

- Year 2009–2010: 525,461 records
- Year 2010–2011: 541,910 records

Total: 1,067,371 records.

Both worksheets were combined into a single dataset using Python and pandas.
The original worksheet name was preserved in the `source_sheet` column.


## 3. Data Ingestion Process

### 3.1 Objective

The objective of the ingestion process is to extract the original Online Retail II dataset from an Excel workbook and load it into a DuckDB database while preserving the source records.

### 3.2 Tools and Technologies

The ingestion pipeline uses the following technologies:

- **Python:** Orchestrates the ingestion process.
- **pandas:** Reads Excel worksheets and combines their records into a single DataFrame.
- **openpyxl:** Provides Excel file-reading support.
- **DuckDB:** Stores the ingested data in a local analytical database.

### 3.3 Pipeline Steps

The ingestion process consists of four main steps:

1. **Extraction:** Read both worksheets from the original Excel workbook.
2. **Validation:** Check that the extracted dataset is not empty, all expected columns are present, and every record has a source worksheet identifier.
3. **Loading:** Register the pandas DataFrame in DuckDB and create the `retail_raw` table.
4. **Verification:** Compare the loaded row count and column names with the extracted source data.

### 3.4 Ingestion Results

The pipeline successfully loaded 1,067,371 records into the `retail_raw` table.

**Source-to-Target Reconciliation**

The number of records extracted from each Excel worksheet was compared with the number of records loaded into `retail_raw`, using the `source_sheet` column.

| Source worksheet | Extracted records | Loaded records |
|---|---:|---:|
| Year 2009–2010 | 525,461 | 525,461 |
| Year 2010–2011 | 541,910 | 541,910 |
| **Total** | **1,067,371** | **1,067,371** |

Both worksheet counts matched exactly, confirming that no records were lost during ingestion.

The original worksheet name was preserved in the `source_sheet` column to maintain data lineage.

The raw table retains missing values, negative quantities, negative prices, cancelled transactions, and duplicate records. No business-level filtering or cleaning was performed during ingestion.


## 4. Database Schema

The ingested data is stored in the DuckDB table `retail_raw`.

The table contains nine columns representing transaction details, product information, customer identifiers, and source metadata.

| Column | DuckDB Data Type | Description |
|---|---|---|
| Invoice | VARCHAR | Invoice number identifying an invoice, which may contain multiple transaction lines. |
| StockCode | VARCHAR | Product or service code. |
| Description | VARCHAR | Product or service description. |
| Quantity | BIGINT | Number of units purchased or returned. |
| InvoiceDate | TIMESTAMP | Date and time of the transaction. |
| Price | DOUBLE | Transaction price recorded in the source dataset. |
| Customer ID | DOUBLE | Identifier assigned to the customer, when available. |
| Country | VARCHAR | Country associated with the transaction. |
| source_sheet | VARCHAR | Original Excel worksheet from which the record was extracted. |

### 4.1 Schema Design Notes

- Invoice and StockCode are stored as VARCHAR because they are identifiers, not numerical measures. They may contain letters as well as digits.
- Quantity is stored as BIGINT because it represents a whole-number quantity.
- InvoiceDate is stored as TIMESTAMP to support date-based analysis.
- Price is stored as DOUBLE to represent decimal numerical values.
- Customer ID is stored as DOUBLE because this is how pandas represented the source column during ingestion. It may be standardized to an integer or string in a downstream transformation.
- source_sheet preserves the origin of each record and supports data lineage.


## 5. Data Quality Assessment

### 5.1 Objective

The purpose of the data quality assessment is to identify missing values, unusual numerical values, cancelled transactions, and duplicate records in the ingested dataset.

These checks help us understand the condition of the source data before applying any transformations.

### 5.2 Validation Results

The following checks were performed on the `retail_raw` table.

| Data Quality Check | SQL Condition | Records Found |
|---|---|---:|
| Total records | COUNT(*) | 1,067,371 |
| Missing product descriptions | Description IS NULL | 4,382 |
| Missing customer identifiers | Customer ID IS NULL | 243,007 |
| Missing prices | Price IS NULL | 0 |
| Missing quantities | Quantity IS NULL | 0 |
| Negative quantities | Quantity < 0 | 22,950 |
| Negative prices | Price < 0 | 5 |
| Zero quantities | Quantity = 0 | 0 |
| Cancelled invoice records | Invoice LIKE 'C%' | 19,494 |
| Duplicate records | Potential duplicate occurrences beyond the first row | Identical values across all nine columns | 12,133 |

### 5.3 Interpretation

The assessment identified several data quality characteristics:

- **Missing product descriptions:** 4,382 records do not contain a product description.
- **Missing customer identifiers:** 243,007 records have no Customer ID. This represents approximately 22.76% of the dataset.
- **Negative quantities:** 22,950 records contain negative quantities. These may represent product returns or other adjustments.
- **Negative prices:** Five records have negative prices. Further inspection showed that all five have the description `Adjust bad debt`, suggesting financial adjustments rather than ordinary product sales.
- **Cancelled invoices:** 19,494 records have invoice numbers beginning with the letter `C`.
- **Potential duplicate records:** Duplicate records were identified by comparing all nine columns of the dataset: Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer ID, Country, and source_sheet.

The analysis identified 11,297 groups of identical records, containing 23,430 rows in total. This means that 12,133 rows are additional occurrences beyond the first row in each group.

For example, if an identical record appears three times, it forms one group containing three rows, of which two are additional occurrences.

These results show that some records appear multiple times with exactly the same values across all nine columns. However, identical records are not necessarily incorrect or accidental duplicates. They may also represent legitimate repeated transaction lines.

The findings are therefore treated as potential duplicates rather than confirmed data errors.


## 6. Business Interpretation and Data Retention Decisions

The data quality assessment identified several characteristics that require attention during downstream data transformations.

The following decisions were made for the raw data layer:

### 6.1 Missing Customer IDs

Records without a Customer ID are retained because they may still contain valid transaction information.

However, these records cannot be reliably attributed to individual customers. Customer-level analysis will need to account for missing identifiers.

### 6.2 Negative Quantities

Negative quantities may represent product returns, cancellations, or other transaction adjustments.

They are retained in the raw layer. Their business meaning will be investigated further before calculating sales and return metrics.

### 6.3 Negative Prices

Five records contain negative prices and have the description `Adjust bad debt`.

These records appear to represent financial adjustments rather than ordinary product sales. They are retained in the raw layer and should be handled separately in downstream financial analysis.

### 6.4 Cancelled Invoices

Invoice numbers beginning with `C` are identified as cancelled transactions in the source dataset.

These records are retained in the raw layer. Downstream analytical models will distinguish cancelled transactions from completed sales.

### 6.5 Duplicate Records

A total of 12,133 additional occurrences beyond the first row in each group were identified by comparing all nine columns.

Although identical records were identified, the available data does not provide enough information to determine whether they represent legitimate repeated transactions or accidental duplicates.

The source dataset does not contain a unique transaction-line identifier that would allow individual transaction lines with otherwise identical values to be distinguished.

Therefore, all records are retained in the raw dataset and are not automatically removed. This approach prevents potentially valid transaction data from being deleted without sufficient evidence.

### 6.6 Data Retention Principle

The raw layer preserves the original source records without business-level filtering or cleaning.

Data standardisation, deduplication, and business-specific filtering will be implemented in downstream transformation models where the rules can be documented and tested.


## 7. Conclusion

The Online Retail II dataset was successfully ingested into DuckDB.

A total of 1,067,371 records from two Excel worksheets were loaded into the `retail_raw` table. The ingestion process preserved the original source data without applying business-level filtering or cleaning.

The data quality assessment identified several issues that require attention during later transformation stages, including:

- Missing customer IDs and product descriptions.
- Negative quantities and negative prices.
- Cancelled invoices.
- Repeated records.

These findings will guide downstream transformations, where data cleaning, standardisation, deduplication, and business rules will be applied.

The raw table will serve as the foundation for building structured, validated, and analysis-ready datasets using SQL and dbt.

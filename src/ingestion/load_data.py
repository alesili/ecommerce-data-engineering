"""
Load the Online Retail II dataset into DuckDB.

This module implements the initial data ingestion pipeline:
1. Extract data from Excel worksheets.
2. Validate the extracted data.
3. Load data into DuckDB.
4. Verify the loaded row count and column names.
"""

import logging
import re
from pathlib import Path

import duckdb
import pandas as pd


# --------------------------------------------------
# Project configuration
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parents[2]

SOURCE_FILE = PROJECT_ROOT / "data" / "raw" / "online_retail_II.xlsx"

DATABASE_FILE = PROJECT_ROOT / "data" / "warehouse" / "ecommerce.duckdb"

SCHEMA_NAME = "main"
TABLE_NAME = "retail_raw"

EXPECTED_COLUMNS = [
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer ID",
    "Country",
    "source_sheet",
]

# --------------------------------------------------
# Logging configuration
# --------------------------------------------------

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)

logger = logging.getLogger(__name__)


# --------------------------------------------------
# Extract
# --------------------------------------------------


def extract_data(source_file: Path) -> pd.DataFrame:
    """
    Read all worksheets from the Excel source
    and combine them into one DataFrame.
    """

    if not source_file.is_file():
        raise FileNotFoundError(f"Source file not found: {source_file}")

    logger.info("Reading Excel source: %s", source_file)

    sheets = pd.read_excel(
        source_file,
        sheet_name=None,
        engine="openpyxl",
    )

    if not sheets:
        raise ValueError("The Excel workbook contains no worksheets.")

    dataframes = []

    for sheet_name, dataframe in sheets.items():
        if dataframe.empty:
            raise ValueError(f"Worksheet '{sheet_name}' is empty.")

        dataframe["source_sheet"] = sheet_name

        logger.info(
            "Extracted %s rows from worksheet '%s'",
            f"{len(dataframe):,}",
            sheet_name,
        )

        dataframes.append(dataframe)

    combined_data = pd.concat(
        dataframes,
        ignore_index=True,
    )

    return combined_data


# --------------------------------------------------
# Validate
# --------------------------------------------------


def validate_data(dataframe: pd.DataFrame) -> None:
    """
    Validate the dataset structure and source lineage.
    """

    if dataframe.empty:
        raise ValueError("Extracted dataset is empty.")

    missing_columns = set(EXPECTED_COLUMNS) - set(dataframe.columns)

    if missing_columns:
        raise ValueError(f"Missing expected columns: {sorted(missing_columns)}")

    if dataframe.columns.tolist() != EXPECTED_COLUMNS:
        raise ValueError(
            "Unexpected columns or incorrect column order. "
            f"Expected: {EXPECTED_COLUMNS}. "
            f"Received: {dataframe.columns.tolist()}."
        )

    if (
        dataframe["source_sheet"].isna()
        | dataframe["source_sheet"].astype(str).str.strip().eq("")
    ).any():
        raise ValueError("Some records have no valid source_sheet value.")

    logger.info("Data validation passed.")
    logger.info("Total rows: %s", f"{len(dataframe):,}")
    logger.info("Total columns: %s", len(dataframe.columns))


# --------------------------------------------------
# Load
# --------------------------------------------------


def load_data(
    dataframe: pd.DataFrame,
    database_file: Path,
    schema_name: str,
    table_name: str,
) -> None:
    """
    Load data into DuckDB without overwriting
    an existing table.
    """

    if dataframe.empty:
        raise ValueError("Cannot load an empty DataFrame.")

    validate_data(dataframe)

    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", schema_name):
        raise ValueError(f"Invalid schema name: {schema_name}")

    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", table_name):
        raise ValueError(f"Invalid table name: {table_name}")

    quoted_table_name = f'"{schema_name}"."{table_name}"'

    database_file.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with duckdb.connect(str(database_file)) as connection:
        connection.execute(f'CREATE SCHEMA IF NOT EXISTS "{schema_name}"')

        existing_table_result = connection.execute(
            """
            SELECT COUNT(*)
            FROM information_schema.tables
            WHERE table_schema = ?
              AND table_name = ?
            """,
            [schema_name, table_name],
        )

        existing_table = existing_table_result.fetchall()[0][0]

        if existing_table:
            raise RuntimeError(
                f"Table '{schema_name}.{table_name}' already exists. "
                "Loading stopped to prevent accidental overwrite."
            )

        connection.register(
            "retail_dataframe",
            dataframe,
        )

        try:
            connection.execute(
                f"""
                CREATE TABLE {quoted_table_name} AS
                SELECT *
                FROM retail_dataframe
                """
            )
        finally:
            connection.unregister("retail_dataframe")

        loaded_rows = connection.execute(
            f"SELECT COUNT(*) FROM {quoted_table_name}"
        ).fetchone()[0]

        loaded_columns = [
            column[0]
            for column in connection.execute(
                f"SELECT * FROM {quoted_table_name} LIMIT 0"
            ).description
        ]

        if loaded_columns != dataframe.columns.tolist():
            raise RuntimeError("Column mismatch between source data and DuckDB table.")

        if loaded_rows != len(dataframe):
            raise RuntimeError(
                "Row count mismatch: "
                f"expected {len(dataframe):,}, "
                f"loaded {loaded_rows:,}."
            )

        logger.info(
            "Successfully loaded %s rows into %s.",
            f"{loaded_rows:,}",
            quoted_table_name,
        )


# --------------------------------------------------
# Main pipeline
# --------------------------------------------------


def main() -> None:
    """
    Execute the complete ingestion pipeline.
    """

    logger.info("Starting Online Retail II ingestion.")

    logger.info("Project root: %s", PROJECT_ROOT)
    logger.info("Database: %s", DATABASE_FILE)

    retail_data = extract_data(SOURCE_FILE)

    load_data(
        retail_data,
        DATABASE_FILE,
        SCHEMA_NAME,
        TABLE_NAME,
    )

    logger.info("Ingestion pipeline completed successfully.")


if __name__ == "__main__":
    main()

import duckdb
import pandas as pd
import pytest

from src.ingestion.load_data import (
    extract_data,
    load_data,
    validate_data,
)


def test_validate_data_accepts_valid_dataframe():
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["Year 2009-2010"],
        }
    )

    validate_data(dataframe)


def test_validate_data_rejects_empty_dataframe():
    dataframe = pd.DataFrame(
        columns=[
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
    )

    with pytest.raises(ValueError, match="Extracted dataset is empty"):
        validate_data(dataframe)


def test_validate_data_rejects_missing_columns():
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
        }
    )

    with pytest.raises(ValueError, match="Missing expected columns"):
        validate_data(dataframe)


def test_validate_data_rejects_incorrect_column_order():
    dataframe = pd.DataFrame(
        {
            "StockCode": ["85048"],
            "Invoice": ["489434"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["Year 2009-2010"],
        }
    )

    with pytest.raises(
        ValueError,
        match="Unexpected columns or incorrect column order",
    ):
        validate_data(dataframe)


def test_validate_data_rejects_missing_source_sheet_values():
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": [None],
        }
    )

    with pytest.raises(
        ValueError,
        match="Some records have no valid source_sheet value",
    ):
        validate_data(dataframe)


def test_load_data_rejects_empty_dataframe(tmp_path):
    dataframe = pd.DataFrame(
        columns=[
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
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    with pytest.raises(
        ValueError,
        match="Cannot load an empty DataFrame.",
    ):
        load_data(
            dataframe,
            database_file,
            "main",
            "retail_raw",
        )

    assert not database_file.exists()


def test_load_data_creates_table_and_loads_records(tmp_path):
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434", "489435"],
            "StockCode": ["85048", "79323P"],
            "Description": [
                "Christmas glass ball",
                "Pink cherry lights",
            ],
            "Quantity": [12, 6],
            "InvoiceDate": [
                pd.Timestamp("2009-12-01 07:45:00"),
                pd.Timestamp("2009-12-01 07:46:00"),
            ],
            "Price": [6.95, 6.75],
            "Customer ID": [13085, 13085],
            "Country": ["United Kingdom", "United Kingdom"],
            "source_sheet": [
                "Year 2009-2010",
                "Year 2009-2010",
            ],
        }
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    load_data(
        dataframe,
        database_file,
        "main",
        "retail_raw",
    )

    with duckdb.connect(str(database_file)) as connection:
        row_count = connection.execute("SELECT COUNT(*) FROM retail_raw").fetchone()[0]

        records = connection.execute(
            """
            SELECT Invoice, StockCode, Quantity, Price, Country
            FROM retail_raw
            ORDER BY Invoice
            """
        ).fetchall()

    assert row_count == 2

    assert records == [
        ("489434", "85048", 12, 6.95, "United Kingdom"),
        ("489435", "79323P", 6, 6.75, "United Kingdom"),
    ]


def test_load_data_rejects_existing_table(tmp_path):
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["Year 2009-2010"],
        }
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    with duckdb.connect(str(database_file)) as connection:
        connection.execute("""
            CREATE TABLE retail_raw (
                Invoice VARCHAR
            )
        """)

    with pytest.raises(RuntimeError, match="already exists"):
        load_data(dataframe, database_file, "main", "retail_raw")


def test_load_data_rejects_invalid_table_name(tmp_path):
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["Year 2009-2010"],
        }
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    with pytest.raises(ValueError, match="Invalid table name"):
        load_data(dataframe, database_file, "main", "123table")


def test_extract_data_combines_worksheets_and_preserves_source_sheet(tmp_path):
    source_file = tmp_path / "test_retail.xlsx"

    sheet_2009 = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
        }
    )

    sheet_2010 = pd.DataFrame(
        {
            "Invoice": ["536365"],
            "StockCode": ["21730"],
            "Description": ["Glass star"],
            "Quantity": [6],
            "InvoiceDate": [pd.Timestamp("2010-12-01 08:26:00")],
            "Price": [4.25],
            "Customer ID": [17850],
            "Country": ["United Kingdom"],
        }
    )

    with pd.ExcelWriter(source_file, engine="openpyxl") as writer:
        sheet_2009.to_excel(
            writer,
            sheet_name="Year 2009-2010",
            index=False,
        )
        sheet_2010.to_excel(
            writer,
            sheet_name="Year 2010-2011",
            index=False,
        )

    result = extract_data(source_file)

    assert len(result) == 2
    assert result["source_sheet"].tolist() == [
        "Year 2009-2010",
        "Year 2010-2011",
    ]


def test_end_to_end_ingestion(tmp_path):
    source_file = tmp_path / "test_retail.xlsx"
    database_file = tmp_path / "test_ecommerce.duckdb"

    sheet_2009 = pd.DataFrame(
        {
            "Invoice": ["489434", "489435"],
            "StockCode": ["85048", "79323P"],
            "Description": ["Christmas glass ball", "Pink cherry lights"],
            "Quantity": [12, 6],
            "InvoiceDate": [
                pd.Timestamp("2009-12-01 07:45:00"),
                pd.Timestamp("2009-12-01 07:46:00"),
            ],
            "Price": [6.95, 6.75],
            "Customer ID": [13085, 13085],
            "Country": ["United Kingdom", "United Kingdom"],
        }
    )

    sheet_2010 = pd.DataFrame(
        {
            "Invoice": ["536365"],
            "StockCode": ["21730"],
            "Description": ["Glass star"],
            "Quantity": [6],
            "InvoiceDate": [pd.Timestamp("2010-12-01 08:26:00")],
            "Price": [4.25],
            "Customer ID": [17850],
            "Country": ["United Kingdom"],
        }
    )

    with pd.ExcelWriter(source_file, engine="openpyxl") as writer:
        sheet_2009.to_excel(
            writer,
            sheet_name="Year 2009-2010",
            index=False,
        )
        sheet_2010.to_excel(
            writer,
            sheet_name="Year 2010-2011",
            index=False,
        )

    extracted_data = extract_data(source_file)

    load_data(
        extracted_data,
        database_file,
        "main",
        "retail_raw",
    )

    with duckdb.connect(str(database_file)) as connection:
        total_rows = connection.execute("SELECT COUNT(*) FROM retail_raw").fetchone()[0]

        worksheet_counts = connection.execute(
            """
            SELECT source_sheet, COUNT(*)
            FROM retail_raw
            GROUP BY source_sheet
            ORDER BY source_sheet
            """
        ).fetchall()

    assert total_rows == 3

    assert worksheet_counts == [
        ("Year 2009-2010", 2),
        ("Year 2010-2011", 1),
    ]


def test_extract_data_rejects_missing_source_file(tmp_path):
    source_file = tmp_path / "missing_retail.xlsx"

    with pytest.raises(
        FileNotFoundError,
        match="Source file not found",
    ):
        extract_data(source_file)


def test_extract_data_rejects_empty_worksheet(tmp_path):
    source_file = tmp_path / "empty_retail.xlsx"

    with pd.ExcelWriter(source_file, engine="openpyxl") as writer:
        pd.DataFrame().to_excel(
            writer,
            sheet_name="Empty Sheet",
            index=False,
        )

    with pytest.raises(
        ValueError,
        match="Worksheet 'Empty Sheet' is empty",
    ):
        extract_data(source_file)


def test_validate_data_rejects_whitespace_only_source_sheet():
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["   "],
        }
    )

    with pytest.raises(
        ValueError,
        match="Some records have no valid source_sheet value",
    ):
        validate_data(dataframe)


def test_load_data_rejects_invalid_schema_name(tmp_path):
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["Year 2009-2010"],
        }
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    with pytest.raises(
        ValueError,
        match="Invalid schema name",
    ):
        load_data(
            dataframe,
            database_file,
            "123schema",
            "retail_raw",
        )

    assert not database_file.exists()


def test_load_data_creates_table_in_custom_schema(tmp_path):
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
            "source_sheet": ["Year 2009-2010"],
        }
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    load_data(
        dataframe,
        database_file,
        "staging",
        "retail_raw",
    )

    with duckdb.connect(str(database_file)) as connection:
        row = connection.execute(
            "SELECT Invoice, Quantity FROM staging.retail_raw"
        ).fetchone()

    assert row == ("489434", 12)


def test_load_data_rejects_dataframe_with_missing_columns(tmp_path):
    dataframe = pd.DataFrame(
        {
            "Invoice": ["489434"],
            "StockCode": ["85048"],
            "Description": ["Christmas glass ball"],
            "Quantity": [12],
            "InvoiceDate": [pd.Timestamp("2009-12-01 07:45:00")],
            "Price": [6.95],
            "Customer ID": [13085],
            "Country": ["United Kingdom"],
        }
    )

    database_file = tmp_path / "test_ecommerce.duckdb"

    with pytest.raises(
        ValueError,
        match="Missing expected columns",
    ):
        load_data(
            dataframe,
            database_file,
            "main",
            "retail_raw",
        )

    assert not database_file.exists()

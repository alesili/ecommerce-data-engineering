# Use Python 3.14 as the base environment
FROM python:3.14-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DBT_PROFILES_DIR=/root/.dbt

# Set the working directory inside the container
WORKDIR /app

# Install Python dependencies
COPY requirements.txt .

RUN python -m pip install --no-cache-dir --upgrade pip \
    && python -m pip install --no-cache-dir -r requirements.txt

# Copy application code and dbt project
COPY src/ ./src/
COPY ecommerce_dbt/ ./ecommerce_dbt/

# Configure dbt profile for the container
RUN mkdir -p /root/.dbt && \
    printf '%s\n' \
    'ecommerce_dbt:' \
    '  target: dev' \
    '  outputs:' \
    '    dev:' \
    '      type: duckdb' \
    '      path: /app/data/warehouse/ecommerce.duckdb' \
    '      threads: 1' \
    > /root/.dbt/profiles.yml

# Run ingestion followed by dbt transformations and tests
CMD ["sh", "-c", "python src/ingestion/load_data.py && cd ecommerce_dbt && dbt build"]
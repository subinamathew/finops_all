import os
import sys
import logging
from datetime import datetime, timedelta
import pandas as pd
from google.cloud import bigquery

# Configure logging to standard output
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

# --- Configuration from Environment Variables ---
# This allows Terraform to manage the configuration, decoupling code from infrastructure.
GCP_PROJECT_ID = os.environ.get("GCP_PROJECT_ID")
BIGQUERY_DATASET_ID = os.environ.get("BIGQUERY_DATASET_ID")
GCS_BUCKET_NAME = os.environ.get("GCS_BUCKET_NAME")

def build_dynamic_query() -> str:
    """Builds a dynamic BigQuery SQL query for yesterday's billing data."""
    if not all([GCP_PROJECT_ID, BIGQUERY_DATASET_ID]):
        raise ValueError("Missing required environment variables: GCP_PROJECT_ID, BIGQUERY_DATASET_ID")

    # Calculate yesterday's date to query the most recent full day of data.
    yesterday = datetime.utcnow() - timedelta(days=1)
    yesterday_str = yesterday.strftime('%Y-%m-%d')

    # Construct the table name dynamically from environment variables.
    table_name = f"`{GCP_PROJECT_ID}.{BIGQUERY_DATASET_ID}.gcp_billing_export_v1_*`"

    query = f"""
        SELECT
            project.id as project_id,
            service.description as service_name,
            SUM(cost) as total_cost
        FROM
            {table_name}
        WHERE
            -- Query data for the previous day
            TIMESTAMP_TRUNC(_PARTITIONTIME, DAY) = TIMESTAMP("{yesterday_str}")
        GROUP BY
            project_id,
            service_name
        ORDER BY
            total_cost DESC
    """
    logging.info(f"Generated query for date: {yesterday_str}")
    return query

def main():
  """Executes a BigQuery query, saves results to a DataFrame, and uploads to GCS."""
  if not GCS_BUCKET_NAME:
      logging.error("GCS_BUCKET_NAME environment variable not set.")
      sys.exit(1)

  try:
    client = bigquery.Client()
    query = build_dynamic_query()

    logging.info("Executing BigQuery query...")
    df = client.query(query).to_dataframe()
    logging.info(f"Query successful. Loaded {len(df)} rows into a DataFrame.")

    if df.empty:
        logging.warning("Query returned no results. Exiting.")
        return

    # Generate a single timestamped filename for consistency
    timestamp_str = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")

    # --- Save as Parquet file ---
    parquet_blob_name = f"billing_export_{timestamp_str}.parquet"
    parquet_gcs_uri = f"gs://{GCS_BUCKET_NAME}/{parquet_blob_name}"

    logging.info(f"Saving DataFrame to GCS as Parquet: {parquet_gcs_uri}")
    df.to_parquet(parquet_gcs_uri, engine='pyarrow', index=False)
    logging.info("Successfully saved Parquet file.")

    # --- Save as Text (CSV) file ---
    csv_blob_name = f"billing_export_{timestamp_str}.csv"
    csv_gcs_uri = f"gs://{GCS_BUCKET_NAME}/{csv_blob_name}"

    logging.info(f"Saving DataFrame to GCS as CSV: {csv_gcs_uri}")
    df.to_csv(csv_gcs_uri, index=False)
    logging.info("Successfully saved CSV file.")

  except Exception as e:
    logging.error(f"An error occurred: {e}", exc_info=True)
    sys.exit(1)

if __name__ == "__main__":
  main()

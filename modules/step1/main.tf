#
# This module is responsible for creating the BigQuery dataset that will be used
# to store the GCP billing export data.
#

# The GCP project ID where the BigQuery dataset will be created.
variable "billing_project_id" {}

# The ID (name) of the BigQuery dataset to create.
variable "billing_dataset_name" {}

# The geographic location where the dataset will reside (e.g., 'US', 'EU').
variable "dataset_location" {}

# The service account email that will be granted viewer access to this dataset.
# This allows the service account (used by Cloud Run) to read the billing data.
variable "iam_project_user" {}

# Creates the BigQuery dataset using the cloud-foundation-fabric module.
# It also assigns the `roles/bigquery.dataViewer` role to the specified
# service account, allowing it to query the data in this dataset.
module "bigquery_dataset" {
  source     = "git::https://github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/bigquery-dataset?ref=v42.0.0"
  project_id = var.billing_project_id
  id         = var.billing_dataset_name
  location   = var.dataset_location
  iam = {
    "roles/bigquery.dataViewer" = ["${var.iam_project_user}"]
  }
}

# IMPORTANT: After this resource is created, you must manually configure the
# Cloud Billing export to point to this newly created dataset in the GCP Console.
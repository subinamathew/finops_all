#
# This module provisions auxiliary resources needed for the billing analysis setup.
# It creates:
# A Google Cloud Storage (GCS) bucket to store artifacts, like query results.
#
# The output of this module (the GCS bucket name) is consumed by other modules,
# such as the Cloud Run job creation module (step3).
#

# The GCP project ID where resources will be created.
variable "billing_project_id" {}

# The service account that requires access to the created resources.
variable "iam_project_user" {}

# Prefix for the GCS bucket name.
variable "gcs_prefix" {}
# The name of the billing dataset, used to construct the GCS bucket name.
variable "billing_dataset_name" {}
# The location for the GCS bucket.
# It's recommended this matches the BigQuery dataset location for data locality.
variable "dataset_location" {}

# Creates a GCS bucket for storing billing-related artifacts.
# The bucket name is constructed from the prefix and the billing dataset name.
module "gcs_bucket" {
  source     = "git::https://github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/gcs?ref=v42.0.0"
  project_id = var.billing_project_id
  prefix     = var.gcs_prefix
  name       = "_${var.billing_dataset_name}"
  # Use the same location as the BigQuery dataset for data co-location.
  location   = var.dataset_location
  versioning = true
  labels = {
    cost-center = "billing"
  }
  # Grant the service account permission to write objects (e.g., query results) to the bucket.
  iam = {
    "roles/storage.objectCreator" = ["${var.iam_project_user}"]
  }
}

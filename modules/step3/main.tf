#
# This module provisions a Google Cloud Run v2 Job.
#
# The job is configured to run a containerized application that performs
# billing analysis. It pulls a specified Docker image from Artifact Registry
# and executes it.
#
# Environment variables are passed to the container to provide it with the
# necessary context, such as the project ID, BigQuery dataset, and GCS bucket name.
# The job runs with a specific service account identity, granting it the
# permissions needed to interact with other GCP services.
#

# The GCP project ID where the Cloud Run job will be created.
variable "billing_project_id" {}
# The name of the BigQuery dataset, passed as an environment variable to the container.
variable "billing_dataset_name" {}
# The name of the Artifact Registry repository where the container image is stored.
variable "artifactory_name" {}
# The name of the GCS bucket for storing output files, passed as an environment variable.
variable "gcs_bucket_name" {}
# The service account email that the Cloud Run job will use as its runtime identity.
variable "iam_project_user" {}
# The geographic region where the Cloud Run job will be deployed.
variable "app_region" {}
# The name for the Cloud Run job resource.
variable "cloud_run_name" {}
# The tag of the Docker image to deploy (e.g., "latest").
variable "image_tag" {}
# The name of the Docker image within the Artifact Registry.
variable "image_name" {}

# This module defines a Cloud Run v2 Job.
# A Job is designed for running tasks that execute and then complete, as opposed
# to a Service which continuously listens for requests.
module "cloud_run" {
  source     = "git::https://github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/cloud-run-v2?ref=v42.0.0"
  project_id = var.billing_project_id
  name       = var.cloud_run_name
  region     = var.app_region
  # `create_job = true` specifies that this resource is a Job, not a Service.
  create_job = true
  # Defines the container(s) to run in the job.
  containers = {
    # The key 'billing-manager' is a logical name for the container within the job definition.
    billing-manager = {
      # Constructs the full path to the Docker image in Artifact Registry.
      image = "${var.app_region}-docker.pkg.dev/${var.billing_project_id}/${var.artifactory_name}/${var.image_name}:${var.image_tag}"
      # Environment variables passed to the container. These are used by the
      # Python script to connect to the correct BigQuery dataset and GCS bucket.
      env = {
        GCP_PROJECT_ID      = var.billing_project_id
        BIGQUERY_DATASET_ID = var.billing_dataset_name
        GCS_BUCKET_NAME     = var.gcs_bucket_name
      }
    }
  }

  # This is a critical setting. It configures the job to run using the identity
  # of the service account created in step0. This grants the container the necessary
  # permissions to access BigQuery and GCS that were assigned to that account.
  service_account = var.iam_project_user

  # Disables deletion protection for easier cleanup in non-production environments.
  # For production, this should be set to 'true'.
  deletion_protection = false
}

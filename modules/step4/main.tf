#
# This module provisions a Google Cloud Scheduler job responsible for triggering
# a Cloud Run v2 Job on a recurring schedule.
#
# The scheduler authenticates to the Cloud Run job's execution endpoint using
# an OAuth token generated from a specified service account. This module also
# grants the necessary 'roles/run.invoker' permission to that service account
# on the target Cloud Run job.
#

# The GCP project ID where the job will be created.
variable "project_id" {}

# The geographic region for the Cloud Scheduler job.
variable "region" {}

# The geographic region where the target Cloud Run job is deployed.
# This is required for setting the IAM policy on the job.
variable "app_region" {}

# The name of the Cloud Scheduler job.
variable "job_name" {}

# The name of the target Cloud Run job to be invoked.
variable "cloud_run_name" {}

# The cron-style schedule for the job (e.g., "10 0 * * 1-5").
variable "schedule" {}

# The service account email used to generate an OAuth token for authenticating with the Cloud Run job.
variable "service_account_email" {}

# The service account identity in IAM format (`serviceAccount:email`) to be granted invoker permissions.
variable "service_account" {}

# The target URI of the Cloud Run job's execution endpoint.
variable "uri" {}

# The IANA time zone name for the schedule (e.g., "America/New_York", "Europe/Berlin").
variable "time_zone" {}

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0" # Pinning to a major version prevents breaking changes.
    }
  }
}

# Configure the Google provider specifically for this module's resources.
# This allows the Cloud Scheduler job to be created in a specific region
# that might differ from the provider configuration in the root module.
provider "google" {
  project = var.project_id
  region  = var.region
}

# Creates the Cloud Scheduler job that triggers the Cloud Run job.
# The job is configured to send an HTTP POST request to the Cloud Run job's
# execution endpoint (`:run`). Authentication is handled via an OAuth token
# generated for the specified service account.
resource "google_cloud_scheduler_job" "google_cloud_scheduler_job" {
  name      = var.job_name
  project   = var.project_id
  region    = var.region
  schedule  = var.schedule
  time_zone = var.time_zone

  http_target {
    uri         = var.uri
    http_method = "POST"
    # The scheduler uses an OAuth token to authenticate its request to Cloud Run.
    # TODO: Switching to OIDC allows more granular audience control.
    oauth_token {
      service_account_email = var.service_account_email
    }
  }
}

# Grants the service account the 'roles/run.invoker' role on the Cloud Run job.
# This permission is required for the Cloud Scheduler job to be able to
# successfully invoke the Cloud Run job's execution endpoint.
resource "google_cloud_run_v2_job_iam_member" "invoker_role" {
  project  = var.project_id
  location = var.app_region
  name     = var.cloud_run_name
  role     = "roles/run.invoker"
  member   = var.service_account
}
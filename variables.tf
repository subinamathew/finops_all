variable "billing_project_id" {
  description = "The ID of the GCP project where all billing analysis resources will be provisioned."
  type        = string
}

variable "billing_dataset_name" {
  description = "The ID (name) of the BigQuery dataset to store the billing export data."
  type        = string
}

variable "dataset_location" {
  description = "The geographic location where the dataset will reside. Must be a supported multi-regional location like 'US' or 'EU'."
  type        = string
  default     = "EU"
}

variable "gcs_prefix" {
  description = "Prefix for the GCS bucket name."
  type        = string
  default     = "billing_export"
}

variable "app_region" {
  description = "The geographic region for regional resources like Artifact Registry and Cloud Run."
  type        = string
}

variable "cloud_run_name" {
  description = "The name for the Cloud Run job."
  type        = string
}

variable "admin" {
  description = "A list of IAM identities (e.g., `user:jane.doe@example.com`) to be granted admin access. Note: This variable is defined but not currently used in the module configurations."
  type        = list(string)
}

variable "image_name" {
  description = "The name of the Docker image in Artifact Registry. Note: The Cloud Run job's internal container key is hardcoded to 'billing-manager', but it uses this variable for the image name."
  type        = string
}

variable "image_tag" {
  description = "The tag of the Docker image to be deployed (e.g., 'latest', 'v1.0.0')."
  type        = string
}

variable "billing_artifactory_name" {
  type        = string
  description = "The name for the Artifact Registry repository to store Docker images for the Cloud Run job."
}

variable "schedule" {
  type        = string
  description = "The cron-style schedule for the Cloud Scheduler job (e.g., '10 0 * * *'). Defaults to 12:10 AM on weekdays."
  default     = "10 0 * * 1-5"

}

variable "schedule_job_region" {
  description = "The geographic region where the Cloud Scheduler job will be created."
  type        = string
}

variable "service_account_name" {
  description = "The name (the part before the '@') for the service account to be created."
  type        = string
}

variable "iam_project_role_list" {
  description = "A list of project-level IAM roles to grant to the service account, enabling it to perform its tasks (e.g., running BigQuery jobs)."
  type        = list(string)
  default = [
    "roles/bigquery.jobUser",
  ]
}

variable "schedule_job_name" {
  description = "The name for the Cloud Scheduler job."
  type        = string
}

variable "time_zone" {
  description = "The IANA time zone name for the Cloud Scheduler job's schedule (e.g., 'Europe/Berlin')."
  type        = string
  default     = "Europe/Berlin"
}
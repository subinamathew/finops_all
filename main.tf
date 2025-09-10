# Step 0: Create the central Service Account and assign it project-level IAM roles.
# This service account will be used as the identity for the Cloud Run job and
# will be granted specific permissions on the other resources (BigQuery, GCS, etc.).
module "iam_roles_creation" {
  source                = "./modules/step0"
  service_account_name  = var.service_account_name
  billing_project_id    = var.billing_project_id
  iam_project_role_list = var.iam_project_role_list
}


# Step 1: Create the BigQuery dataset to store billing export data.
# After this is created, the billing export must be manually configured in the
# GCP Console to point to this dataset.
module "bq_dataset_creation" {
  source = "./modules/step1"

  billing_dataset_name = var.billing_dataset_name
  billing_project_id   = var.billing_project_id
  dataset_location     = var.dataset_location
  # The service account is granted viewer access to the dataset.
  # We use the `iam_project_user` output which is in the `serviceAccount:email` format.
  iam_project_user = module.iam_roles_creation.iam_project_user
}

# Step 2: Create a Google Cloud Storage bucket to store artifacts like query results.
module "gcs_creation" {
  source = "./modules/step2"

  billing_project_id = var.billing_project_id
  # The service account is granted objectCreator access to the GCS bucket.
  # We use the `iam_project_user` output which is in the `serviceAccount:email` format.
  iam_project_user         = module.iam_roles_creation.iam_project_user
  gcs_prefix               = var.gcs_prefix
  billing_dataset_name     = var.billing_dataset_name
  dataset_location         = var.dataset_location
}

# Step 2a: Create an Artifact Registry repository for storing the Docker image.
module "gcr_creation" {
  source = "./modules/step2a"

  billing_project_id = var.billing_project_id
  # The service account is granted writer access to the Artifact Registry.
  # We use the `iam_project_user` output which is in the `serviceAccount:email` format.
  iam_project_user         = module.iam_roles_creation.iam_project_user
  app_region               = var.app_region
  billing_artifactory_name = var.billing_artifactory_name
}

# Step 3: Create the Cloud Run Job to execute the containerized billing analysis.
# This job will execute the containerized billing analysis script.
# It depends on the GCS bucket and Artifact Registry being created first.
module "cloud_run_creation" {
  source     = "./modules/step3"
  # Explicitly depend on the GCS and Artifact Registry modules to ensure they are created first.
  depends_on = [module.gcs_creation, module.gcr_creation]

  billing_project_id   = var.billing_project_id
  billing_dataset_name = var.billing_dataset_name
  # The name of the Artifact Registry created in Step 2a.
  artifactory_name = var.billing_artifactory_name
  # The name of the GCS bucket created in Step 2, passed as an environment variable to the container.
  gcs_bucket_name = module.gcs_creation.gcs_bucket_name
  # The job runs *as* this service account. We use the raw email format for this.
  iam_project_user = module.iam_roles_creation.iam_project_user_email
  app_region       = var.app_region
  cloud_run_name   = var.cloud_run_name
  image_tag        = var.image_tag
  image_name       = var.image_name
}

# Step 4: Create a Cloud Scheduler job to trigger the Cloud Run job on a schedule.
# This job invokes the Cloud Run job's execution endpoint on a defined schedule.
module "cloud_scheduler_job_creation" {
  source = "./modules/step4"

  project_id = var.billing_project_id
  # The region for the scheduler job.
  region         = var.schedule_job_region
  app_region     = var.app_region
  job_name       = var.schedule_job_name
  schedule       = var.schedule
  cloud_run_name = var.cloud_run_name
  time_zone      = var.time_zone

  # The target URI is the API endpoint to execute the Cloud Run v2 Job.
  uri =    module.cloud_run_creation.job_uri

  # The scheduler uses the service account to authenticate its request to Cloud Run.
  # This requires the service account to have the "roles/run.invoker" permission.
  # which is granted within the step4 module.
  service_account_email = module.iam_roles_creation.iam_project_user_email
  service_account       = module.iam_roles_creation.iam_project_user

}
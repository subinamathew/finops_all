#
# This module provisions auxiliary resources needed for the billing analysis setup.
# It creates:
# A Google Artifact Registry repository to store Docker container images.
#
# The output of this module (the Artifact Registry ID) is consumed by other
# modules, such as the Cloud Run job creation module (step3).
#

# The GCP project ID where resources will be created.
variable "billing_project_id" {}

# The service account that requires access to the created resources.
variable "iam_project_user" {}

# The geographic region for the Artifact Registry.
variable "app_region" {}

# The name for the Artifact Registry repository.
variable "billing_artifactory_name" {}

# Creates a Docker repository in Artifact Registry to store container images
# for the Cloud Run job.
module "docker_artifact_registry" {
  source     = "git::https://github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/artifact-registry?ref=v42.0.0"
  location   = var.app_region
  project_id = var.billing_project_id
  name       = var.billing_artifactory_name
  format     = { docker = { standard = {} } }
  iam = {
    # Grant the service account permission to push images to the repository.
    "roles/artifactregistry.writer" = ["${var.iam_project_user}"]
  }
}

#
# This module creates a Google Cloud Service Account and assigns it a set of
# project-level IAM roles. This service account is intended to be used by
# other resources in the billing infrastructure, such as Cloud Run and
# Cloud Scheduler, to grant them the necessary permissions to operate.
#

# The GCP project ID where the service account will be created and roles will be assigned.
variable "billing_project_id" {}

# The desired name for the service account (the part before the '@').
variable "service_account_name" {}

# A list of IAM roles to be assigned to the service account at the project level.
variable "iam_project_role_list" {}

# Creates the service account and binds the specified IAM roles to it.
# It uses the `iam-service-account` module from the Cloud Foundation Fabric.
module "iam_roles_creation" {
  source = "git::https://github.com/GoogleCloudPlatform/cloud-foundation-fabric.git//modules/iam-service-account?ref=v42.0.0"

  name       = var.service_account_name
  project_id = var.billing_project_id
  # `iam` is used for assigning roles on the service account resource itself (e.g., who can impersonate it).
  # It is empty here as we are only assigning project-level roles to the service account.
  iam = {}
  # `iam_project_roles` assigns roles to the service account at the project level.
  # The key is the project ID, and the value is the list of roles.
  iam_project_roles = {
    "${var.billing_project_id}" = var.iam_project_role_list
  }
}

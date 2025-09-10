output "iam_project_user" {
  description = "The new service account email in IAM format (`serviceAccount:email`)."
  value       = module.iam_roles_creation.iam_email
}

output "iam_project_user_email" {
  description = "The email of the new service account."
  value       = module.iam_roles_creation.email
}
output "gcs_bucket_name" {
  description = "The unique name of the GCS bucket created to store billing artifacts."
  value       = module.gcs_bucket.name
}

output "job_uri" {
  description = "The invocation URI of the Cloud Run v2 Job."
  # The CFF module for Cloud Run v2 exposes the job resource, which contains the URI.
  # This allows other resources to trigger the job without hardcoding URLs.
  value       = "https://${module.cloud_run.job.location}-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${module.cloud_run.job.project}/jobs/${module.cloud_run.job.name}:run"
}

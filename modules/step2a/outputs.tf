output "artifact_registry_id" {
  description = "The full ID of the Artifact Registry repository, used for referencing it in other resources."
  value       = module.docker_artifact_registry.id
}

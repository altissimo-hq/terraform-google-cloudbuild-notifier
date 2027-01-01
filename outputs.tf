output "bucket" {
  description = "Bucket used by this module"
  value       = local.bucket_name
}

output "invoker_service_account" {
  description = "Email address of the Service Account used to invoke the Cloud Run service"
  value       = local.invoker_service_account
}

output "pubsub_subscription" {
  description = "Pub/Sub Subscription created by this module"
  value       = google_pubsub_subscription.cloud-builds.id
}

output "pubsub_topic" {
  description = "Pub/Sub Topic used by this module"
  value       = local.pubsub_topic_id
}

output "runtime_service_account" {
  description = "Email address of the Service Account the Cloud Run service runs as"
  value       = local.runtime_service_account
}

output "service" {
  description = "Cloud Run v2 Service ID created by this module"
  value       = google_cloud_run_v2_service.cloud-build-slack-notifier.id
}

output "service_uri" {
  description = "URI of the Cloud Run v2 Service created by this module"
  value       = google_cloud_run_v2_service.cloud-build-slack-notifier.uri
}

output "slack_notifier_config" {
  description = "Content of the Slack Notifier Config (YAML)"
  value       = local.slack_config
}

output "slack_notifier_template" {
  description = "Content of the Slack Notifier Template (JSON)"
  value       = local.slack_template
}

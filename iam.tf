resource "google_service_account" "runtime" {
  count        = var.runtime_service_account == null ? 1 : 0
  project      = var.project_id
  account_id   = "cloud-build-notifier"
  display_name = "Cloud Build Slack notifier runtime"
}

resource "google_service_account" "invoker" {
  count        = var.service_account == null ? 1 : 0
  project      = var.project_id
  account_id   = "cloud-build-notifier-invoker"
  display_name = "Cloud Build Slack notifier invoker"
}

resource "google_secret_manager_secret_iam_member" "webhook" {
  project   = var.slack_webhook_project
  secret_id = var.slack_webhook_secret_name
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${local.runtime_service_account}"
}

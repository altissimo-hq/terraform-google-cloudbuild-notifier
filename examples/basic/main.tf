# Cloud Build notifications to Slack, with the prerequisites the module
# doesn't create: the invoker service account and read access to the
# webhook secret. The secret itself (the Slack incoming webhook URL) is
# added by hand, so its value never lands in Terraform state.

provider "google" {}

locals {
  project_id = "my-project"
}

data "google_project" "project" {
  project_id = local.project_id
}

# Pub/Sub pushes each build to the notifier as this service account.
resource "google_service_account" "invoker" {
  project      = local.project_id
  account_id   = "cloud-build-notifier-invoker"
  display_name = "Cloud Build notifier invoker"
}

# The notifier runs as the Compute Engine default service account, which
# needs to read the webhook secret.
resource "google_secret_manager_secret_iam_member" "webhook" {
  project   = local.project_id
  secret_id = "slack-cloudbuild-webhook"
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${data.google_project.project.number}-compute@developer.gserviceaccount.com"
}

module "cloudbuild_notifier" {
  source  = "altissimo-hq/cloudbuild-notifier/google"
  version = "~> 2.1"

  project_id            = local.project_id
  bucket                = "${local.project_id}-cloud-build-notifier"
  service_account       = google_service_account.invoker.email
  slack_webhook_project = local.project_id

  depends_on = [google_secret_manager_secret_iam_member.webhook]
}

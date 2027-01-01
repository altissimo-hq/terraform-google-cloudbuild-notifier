resource "google_pubsub_topic" "cloud-builds" {
  count   = var.create_pubsub_topic ? 1 : 0
  name    = var.pubsub_topic
  project = var.project_id

  labels = {
    service = "cloud-build-notifier"
  }

}

# Look the topic up only when this module doesn't create it: a data source
# read at plan time fails while the topic doesn't exist yet.
data "google_pubsub_topic" "cloud-builds" {
  count   = var.create_pubsub_topic ? 0 : 1
  name    = var.pubsub_topic
  project = var.project_id
}

resource "google_pubsub_subscription" "cloud-builds" {
  name    = var.subscription_name
  project = var.project_id
  topic   = local.pubsub_topic_id

  labels = {
    service = "cloud-build-notifier"
  }

  push_config {
    oidc_token {
      service_account_email = local.invoker_service_account
    }
    push_endpoint = google_cloud_run_v2_service.cloud-build-slack-notifier.uri
  }
}

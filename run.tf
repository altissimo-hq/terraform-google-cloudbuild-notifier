resource "google_cloud_run_v2_service" "cloud-build-slack-notifier" {
  name     = var.service_name
  project  = var.project_id
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"

  # google >= 6.0 defaults deletion_protection to true, which would block
  # replace_triggered_by whenever the notifier config or template changes.
  deletion_protection = false

  labels = {
    service = "cloud-build-notifier"
  }

  template {
    service_account = local.runtime_service_account

    containers {
      image = var.slack_notifier_image
      env {
        name  = "CONFIG_PATH"
        value = "gs://${local.bucket_name}/${var.slack_notifier_config_path}"
      }
      env {
        name  = "PROJECT_ID"
        value = var.project_id
      }
    }
  }

  depends_on = [
    google_storage_bucket_iam_member.build-notifier-runtime,
    google_secret_manager_secret_iam_member.webhook,
  ]

  lifecycle {
    replace_triggered_by = [
      google_storage_bucket_object.slack-config-yaml,
      google_storage_bucket_object.slack-template-json,
    ]
  }
}

resource "google_cloud_run_v2_service_iam_member" "cloud-build-slack-notifier-invoker" {
  project  = google_cloud_run_v2_service.cloud-build-slack-notifier.project
  location = google_cloud_run_v2_service.cloud-build-slack-notifier.location
  name     = google_cloud_run_v2_service.cloud-build-slack-notifier.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${local.invoker_service_account}"

  lifecycle {
    replace_triggered_by = [
      google_cloud_run_v2_service.cloud-build-slack-notifier,
    ]
  }
}

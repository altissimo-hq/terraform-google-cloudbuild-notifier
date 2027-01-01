mock_provider "google" {
  mock_resource "google_service_account" {
    defaults = {
      email = "mock-sa@example-project.iam.gserviceaccount.com"
    }
  }

  mock_resource "google_cloud_run_v2_service" {
    defaults = {
      id  = "projects/example-project/locations/us-central1/services/cloud-build-slack-notifier"
      uri = "https://cloud-build-slack-notifier-example.a.run.app"
    }
  }

  mock_data "google_storage_bucket" {
    defaults = {
      name = "existing-notifier-bucket"
    }
  }

  mock_data "google_pubsub_topic" {
    defaults = {
      id = "projects/example-project/topics/cloud-builds"
    }
  }
}

run "defaults_create_service_accounts_bucket_topic_and_cloud_run_v2" {
  command = plan

  variables {
    project_id            = "example-project"
    bucket                = "example-project-cloud-build-notifier"
    slack_webhook_project = "example-project"
  }

  assert {
    condition     = length(google_service_account.runtime) == 1 && google_service_account.runtime[0].account_id == "cloud-build-notifier"
    error_message = "Expected dedicated runtime service account to be created by default."
  }

  assert {
    condition     = length(google_service_account.invoker) == 1 && google_service_account.invoker[0].account_id == "cloud-build-notifier-invoker"
    error_message = "Expected dedicated invoker service account to be created by default."
  }

  assert {
    condition     = length(google_storage_bucket.build-notifier) == 1 && google_storage_bucket.build-notifier[0].uniform_bucket_level_access == true && google_storage_bucket.build-notifier[0].public_access_prevention == "enforced"
    error_message = "Expected hardened bucket with UBLA and enforced public access prevention."
  }

  assert {
    condition     = length(google_storage_bucket_iam_member.build-notifier-runtime) == 1 && google_storage_bucket_iam_member.build-notifier-runtime[0].role == "roles/storage.objectViewer"
    error_message = "Expected runtime service account to receive roles/storage.objectViewer on the config bucket."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.webhook.role == "roles/secretmanager.secretAccessor" && google_secret_manager_secret_iam_member.webhook.project == "example-project" && google_secret_manager_secret_iam_member.webhook.secret_id == "slack-cloudbuild-webhook"
    error_message = "Expected runtime service account to receive roles/secretmanager.secretAccessor on the webhook secret."
  }

  assert {
    condition     = google_cloud_run_v2_service.cloud-build-slack-notifier.deletion_protection == false
    error_message = "Expected deletion_protection = false so replace_triggered_by can replace the service."
  }

  assert {
    condition     = can(regex("@sha256:[a-f0-9]{64}$", google_cloud_run_v2_service.cloud-build-slack-notifier.template[0].containers[0].image))
    error_message = "Expected default slack_notifier_image to be pinned to a sha256 digest."
  }

  assert {
    condition     = google_cloud_run_v2_service_iam_member.cloud-build-slack-notifier-invoker.role == "roles/run.invoker"
    error_message = "Expected invoker service account to receive roles/run.invoker on the Cloud Run v2 service."
  }

  assert {
    condition     = length(google_pubsub_topic.cloud-builds) == 1
    error_message = "Expected Pub/Sub topic to be created by default."
  }
}

run "bring_your_own_service_accounts_bucket_and_topic" {
  command = plan

  variables {
    project_id              = "example-project"
    bucket                  = "existing-notifier-bucket"
    create_bucket           = false
    create_pubsub_topic     = false
    slack_webhook_project   = "shared-secrets-project"
    runtime_service_account = "custom-runtime@example-project.iam.gserviceaccount.com"
    service_account         = "custom-invoker@example-project.iam.gserviceaccount.com"
    service_name            = "cloud-build-slack-notifier-2"
    subscription_name       = "cloud-builds-notifier-2"
    trigger_region          = "global"
  }

  assert {
    condition     = length(google_service_account.runtime) == 0
    error_message = "Expected no runtime service account created when runtime_service_account is provided."
  }

  assert {
    condition     = length(google_service_account.invoker) == 0
    error_message = "Expected no invoker service account created when service_account is provided."
  }

  assert {
    condition     = length(google_storage_bucket.build-notifier) == 0 && length(google_storage_bucket_iam_member.build-notifier-runtime) == 0
    error_message = "Expected no bucket or bucket IAM member when create_bucket is false."
  }

  assert {
    condition     = length(google_pubsub_topic.cloud-builds) == 0
    error_message = "Expected no Pub/Sub topic created when create_pubsub_topic is false."
  }

  assert {
    condition     = google_cloud_run_v2_service.cloud-build-slack-notifier.template[0].service_account == "custom-runtime@example-project.iam.gserviceaccount.com"
    error_message = "Expected Cloud Run v2 service to run as custom runtime_service_account."
  }

  assert {
    condition     = google_secret_manager_secret_iam_member.webhook.project == "shared-secrets-project" && google_secret_manager_secret_iam_member.webhook.member == "serviceAccount:custom-runtime@example-project.iam.gserviceaccount.com"
    error_message = "Expected custom runtime_service_account to receive secretAccessor in slack_webhook_project."
  }

  assert {
    condition     = google_cloud_run_v2_service_iam_member.cloud-build-slack-notifier-invoker.member == "serviceAccount:custom-invoker@example-project.iam.gserviceaccount.com"
    error_message = "Expected custom service_account to receive roles/run.invoker."
  }

  assert {
    condition     = google_pubsub_subscription.cloud-builds.push_config[0].oidc_token[0].service_account_email == "custom-invoker@example-project.iam.gserviceaccount.com"
    error_message = "Expected Pub/Sub push subscription to authenticate as custom service_account."
  }

  assert {
    condition     = output.runtime_service_account == "custom-runtime@example-project.iam.gserviceaccount.com" && output.invoker_service_account == "custom-invoker@example-project.iam.gserviceaccount.com"
    error_message = "Expected outputs to reflect custom runtime and invoker service accounts."
  }
}

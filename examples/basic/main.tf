# Cloud Build notifications to Slack.
#
# The only prerequisite is the Secret Manager secret holding the Slack
# incoming webhook URL (created and populated out-of-band so the URL stays
# out of Terraform state). The module creates both the runtime and invoker
# service accounts and grants the runtime service account access to the
# webhook secret and config bucket.

provider "google" {}

locals {
  project_id = "my-project"
}

module "cloudbuild_notifier" {
  # In your own config, use:
  #   source  = "altissimo-hq/cloudbuild-notifier/google"
  #   version = "~> 3.0"
  source = "../.."

  project_id            = local.project_id
  bucket                = "${local.project_id}-cloud-build-notifier"
  slack_webhook_project = local.project_id
}

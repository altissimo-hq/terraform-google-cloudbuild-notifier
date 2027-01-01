variable "bucket" {
  description = "Google Storage Bucket containing the Cloud Build Notifier configuration"
  type        = string
}

variable "create_bucket" {
  description = "Create the Bucket. Defaults to true."
  type        = bool
  default     = true
}

variable "create_pubsub_topic" {
  description = "Create the Pub/Sub Topic. Defaults to true."
  type        = bool
  default     = true
}

variable "filter" {
  description = "CEL filter that captures the Cloud Build messages to send to the Cloud Build Notifiers."
  type        = string
  default     = "build.status in [Build.Status.SUCCESS, Build.Status.FAILURE, Build.Status.TIMEOUT]"
}

variable "project_id" {
  description = "Google Cloud Project"
  type        = string
}

variable "pubsub_topic" {
  description = "Google Cloud Pub/Sub Topic that will receive Cloud Build notifications."
  type        = string
  default     = "cloud-builds"
}

variable "region" {
  description = "Google Cloud Region"
  type        = string
  default     = "us-central1"
}

variable "runtime_service_account" {
  description = "Email address of the Service Account the Cloud Run service runs as. When null (the default), the module creates cloud-build-notifier@<project_id>.iam.gserviceaccount.com."
  type        = string
  default     = null
}

variable "service_account" {
  description = "Email address of the Service Account Pub/Sub uses to invoke the Cloud Run service. When null (the default), the module creates cloud-build-notifier-invoker@<project_id>.iam.gserviceaccount.com."
  type        = string
  default     = null
}

variable "service_name" {
  description = "Name of the Cloud Run Service to deploy"
  type        = string
  default     = "cloud-build-slack-notifier"
}

variable "slack_config_yaml" {
  description = "Slack Notifier configuration (YAML string). null uses the built-in config, which reads the webhook from Secret Manager and the template from the bucket."
  type        = string
  default     = null
}

variable "slack_template_json" {
  description = "Slack Notifier message template (Slack Block Kit JSON with Go template fields). null uses the built-in template, which links the build, trigger, repository, branch and commit."
  type        = string
  default     = null
}

variable "slack_notifier_config_path" {
  description = "Path to the Slack Notifier config file in the Google Storage Bucket"
  type        = string
  default     = "slack-notifications.yaml"
}

variable "slack_notifier_template_path" {
  description = "Path to the Slack Notifier template file in the Google Storage Bucket"
  type        = string
  default     = "slack-template.json"
}

variable "slack_notifier_image" {
  description = "Container image containing the Cloud Build Notifier for Slack (pinned to a digest by default)"
  type        = string
  default     = "us-east1-docker.pkg.dev/gcb-release/cloud-build-notifiers/slack:latest@sha256:55d7dcdd93e0e1d826977fbf36129b14d98729d823572ed2cf4d57e51fc0080f"
}

variable "slack_webhook_project" {
  description = "Google Cloud Project containing the Slack Webhook"
  type        = string
}

variable "slack_webhook_secret_name" {
  description = "Google Cloud Secret containing the Slack Webhook"
  type        = string
  default     = "slack-cloudbuild-webhook"
}

variable "slack_webhook_secret_version" {
  description = "Google Cloud Secret Version containing the Slack Webhook"
  type        = string
  default     = "latest"
}

variable "subscription_name" {
  description = "Name of the Pub/Sub push subscription that delivers builds to the notifier. Change it to run more than one notifier in a project."
  type        = string
  default     = "cloud-builds-notifier"
}

variable "trigger_region" {
  description = "Region of the Cloud Build triggers, used for the trigger link in the built-in template (global for global triggers). Defaults to region."
  type        = string
  default     = null
}

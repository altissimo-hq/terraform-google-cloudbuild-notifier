# Altissimo - Cloud Build Notifier for Slack (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-google-cloudbuild-notifier/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-google-cloudbuild-notifier/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fcloudbuild-notifier%2Fgoogle&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/cloudbuild-notifier/google/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fcloudbuild-notifier%2Fgoogle&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/cloudbuild-notifier/google/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-google-cloudbuild-notifier/blob/main/main.tf)
[![Google Provider >=5.33.0](https://img.shields.io/badge/google-%3E%3D5.33.0-4285F4?logo=googlecloud&logoColor=white)](https://registry.terraform.io/providers/hashicorp/google/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-google-cloudbuild-notifier)](https://github.com/altissimo-hq/terraform-google-cloudbuild-notifier/blob/main/LICENSE)

A Terraform module that deploys Google's [Cloud Build Slack notifier](https://cloud.google.com/build/docs/configuring-notifications/configure-slack) on Cloud Run, so Cloud Build posts each build's result to a Slack channel.

Published on the Terraform Registry as [`altissimo-hq/cloudbuild-notifier/google`](https://registry.terraform.io/modules/altissimo-hq/cloudbuild-notifier/google).

## How it works

Cloud Build publishes every build to the `cloud-builds` Pub/Sub topic. A push subscription sends each message to the notifier, a Cloud Run service, as the invoker service account. The notifier keeps the builds that match `filter`, renders the Slack template, and posts it to the webhook stored in Secret Manager. The module creates:

* the `cloud-builds` topic (unless `create_pubsub_topic = false`) and the push subscription;
* a bucket for the notifier's config and template (unless `create_bucket = false`), with object access (`roles/storage.legacyObjectOwner`) for the Compute Engine default service account;
* the config and template objects in the bucket;
* the Cloud Run service and the invoker's `roles/run.invoker` on it.

## Usage

```hcl
module "cloudbuild_notifier" {
  source  = "altissimo-hq/cloudbuild-notifier/google"
  version = "~> 2.1"

  project_id            = "my-project"
  bucket                = "my-project-cloud-build-notifier"
  service_account       = "cloud-build-notifier-invoker@my-project.iam.gserviceaccount.com"
  slack_webhook_project = "my-project"
}
```

[`examples/basic`](examples/basic) also creates the invoker service account and the secret access.

## Before you apply

You provide:

* **The Slack webhook,** stored as a Secret Manager secret: `slack_webhook_secret_name` (default `slack-cloudbuild-webhook`) in `slack_webhook_project`. Create the secret and add its value by hand, so the URL stays out of Terraform state.
* **Secret access for the notifier.** The notifier runs as the Compute Engine default service account (`PROJECT_NUMBER-compute@developer.gserviceaccount.com`), which needs `roles/secretmanager.secretAccessor` on the secret.
* **The Compute Engine API** enabled in `project_id`: the module looks up that default service account. Cloud Run, Pub/Sub, Cloud Build and Secret Manager must be enabled too.
* **An invoker service account,** passed as `service_account`. Pub/Sub signs each push with it, and the module grants it `roles/run.invoker` on the service.
* **Projects that enabled Pub/Sub on or before April 8, 2021 only:** the Pub/Sub service agent (`service-PROJECT_NUMBER@gcp-sa-pubsub.iam.gserviceaccount.com`) needs `roles/iam.serviceAccountTokenCreator` to sign pushes. Newer projects have it already.

## Things to know

* **The built-in template assumes GitHub triggers.** It links the repository, branch and commit with the `REPO_FULL_NAME`, `BRANCH_NAME` and `COMMIT_SHA` substitutions that GitHub triggers set. Its trigger link uses `trigger_region` (default: `region`; use `global` for global triggers). Pass `slack_template_json` and `slack_config_yaml` to change either.
* **Changing the config or template replaces the Cloud Run service** (and its invoker grant), because the notifier only reads them at startup. Expect a short gap in notifications on that apply.
* **The image is `slack:latest`.** Pin `slack_notifier_image` to a digest if you want deploys to be repeatable.
* **One notifier per project by default.** The subscription is named `cloud-builds-notifier`; set `subscription_name` (and `service_name`) to run a second one.
* **Providers and credentials:** since 2.0.0 the module has no `provider` block of its own. It uses your `google` provider, including its credentials and any `impersonate_service_account`, and works with `count`, `for_each` and `depends_on`. When upgrading from 1.x, which always ran with Application Default Credentials, make sure your provider has the access the module needs, and review the plan.

---

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 5.33.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | >= 5.33.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_cloud_run_service.cloud-build-slack-notifier](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_service) | resource |
| [google_cloud_run_service_iam_member.cloud-build-slack-notifier-invoker](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_service_iam_member) | resource |
| [google_pubsub_subscription.cloud-builds](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription) | resource |
| [google_pubsub_topic.cloud-builds](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic) | resource |
| [google_storage_bucket.build-notifier](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket) | resource |
| [google_storage_bucket_iam_member.build-notifier-compute](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_iam_member) | resource |
| [google_storage_bucket_object.slack-config-yaml](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |
| [google_storage_bucket_object.slack-template-json](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_object) | resource |
| [google_compute_default_service_account.default](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/compute_default_service_account) | data source |
| [google_pubsub_topic.cloud-builds](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/pubsub_topic) | data source |
| [google_storage_bucket.bucket](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/storage_bucket) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bucket"></a> [bucket](#input\_bucket) | Google Storage Bucket containing the Cloud Build Notifier configuration | `string` | n/a | yes |
| <a name="input_create_bucket"></a> [create\_bucket](#input\_create\_bucket) | Create the Bucket. Defaults to true. | `bool` | `true` | no |
| <a name="input_create_pubsub_topic"></a> [create\_pubsub\_topic](#input\_create\_pubsub\_topic) | Create the Pub/Sub Topic. Defaults to true. | `bool` | `true` | no |
| <a name="input_filter"></a> [filter](#input\_filter) | CEL filter that captures the Cloud Build messages to send to the Cloud Build Notifiers. | `string` | `"build.status in [Build.Status.SUCCESS, Build.Status.FAILURE, Build.Status.TIMEOUT]"` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud Project | `string` | n/a | yes |
| <a name="input_pubsub_topic"></a> [pubsub\_topic](#input\_pubsub\_topic) | Google Cloud Pub/Sub Topic that will receive Cloud Build notifications. | `string` | `"cloud-builds"` | no |
| <a name="input_region"></a> [region](#input\_region) | Google Cloud Region | `string` | `"us-central1"` | no |
| <a name="input_service_account"></a> [service\_account](#input\_service\_account) | Email address of the Service Account used to invoke the Cloud Run Service | `string` | n/a | yes |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | Name of the Cloud Run Service to deploy | `string` | `"cloud-build-slack-notifier"` | no |
| <a name="input_slack_config_yaml"></a> [slack\_config\_yaml](#input\_slack\_config\_yaml) | Slack Notifier configuration (YAML string). null uses the built-in config, which reads the webhook from Secret Manager and the template from the bucket. | `string` | `null` | no |
| <a name="input_slack_notifier_config_path"></a> [slack\_notifier\_config\_path](#input\_slack\_notifier\_config\_path) | Path to the Slack Notifier config file in the Google Storage Bucket | `string` | `"slack-notifications.yaml"` | no |
| <a name="input_slack_notifier_image"></a> [slack\_notifier\_image](#input\_slack\_notifier\_image) | Container Image containing the Cloud Build Notifier for Slack | `string` | `"us-east1-docker.pkg.dev/gcb-release/cloud-build-notifiers/slack:latest"` | no |
| <a name="input_slack_notifier_template_path"></a> [slack\_notifier\_template\_path](#input\_slack\_notifier\_template\_path) | Path to the Slack Notifier template file in the Google Storage Bucket | `string` | `"slack-template.json"` | no |
| <a name="input_slack_template_json"></a> [slack\_template\_json](#input\_slack\_template\_json) | Slack Notifier message template (Slack Block Kit JSON with Go template fields). null uses the built-in template, which links the build, trigger, repository, branch and commit. | `string` | `null` | no |
| <a name="input_slack_webhook_project"></a> [slack\_webhook\_project](#input\_slack\_webhook\_project) | Google Cloud Project containing the Slack Webhook | `string` | n/a | yes |
| <a name="input_slack_webhook_secret_name"></a> [slack\_webhook\_secret\_name](#input\_slack\_webhook\_secret\_name) | Google Cloud Secret containing the Slack Webhook | `string` | `"slack-cloudbuild-webhook"` | no |
| <a name="input_slack_webhook_secret_version"></a> [slack\_webhook\_secret\_version](#input\_slack\_webhook\_secret\_version) | Google Cloud Secret Version containing the Slack Webhook | `string` | `"latest"` | no |
| <a name="input_subscription_name"></a> [subscription\_name](#input\_subscription\_name) | Name of the Pub/Sub push subscription that delivers builds to the notifier. Change it to run more than one notifier in a project. | `string` | `"cloud-builds-notifier"` | no |
| <a name="input_trigger_region"></a> [trigger\_region](#input\_trigger\_region) | Region of the Cloud Build triggers, used for the trigger link in the built-in template (global for global triggers). Defaults to region. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket"></a> [bucket](#output\_bucket) | Bucket used by this module |
| <a name="output_pubsub_subscription"></a> [pubsub\_subscription](#output\_pubsub\_subscription) | Pub/Sub Subscription created by this module |
| <a name="output_pubsub_topic"></a> [pubsub\_topic](#output\_pubsub\_topic) | Pub/Sub Topic used by this module |
| <a name="output_service"></a> [service](#output\_service) | Cloud Run Service created by this module |
| <a name="output_slack_notifier_config"></a> [slack\_notifier\_config](#output\_slack\_notifier\_config) | Content of the Slack Notifier Config (YAML) |
| <a name="output_slack_notifier_template"></a> [slack\_notifier\_template](#output\_slack\_notifier\_template) | Content of the Slack Notifier Template (JSON) |
<!-- END_TF_DOCS -->

## Using this module with an AI agent

Altissimo publishes an [agent skill](https://github.com/altissimo-hq/agent-skills) for its
Terraform modules. It teaches AI coding agents how this module behaves, what to check
before an apply, how to upgrade it, and how to report a problem.

- **Claude Code:** `/plugin marketplace add altissimo-hq/agent-skills`, then
  `/plugin install terraform-modules@altissimo-skills`
- **Codex:** `codex plugin marketplace add https://github.com/altissimo-hq/agent-skills.git`,
  then `codex plugin add terraform-modules@altissimo-skills`
- **Other agents:** see the [agent-skills README](https://github.com/altissimo-hq/agent-skills#readme).

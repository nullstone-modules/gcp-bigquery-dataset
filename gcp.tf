data "google_client_config" "this" {}
data "google_project" "this" {}

locals {
  project_id = data.google_project.this.project_id

  // The dataset resides in the region configured for the Nullstone environment.
  location = data.google_client_config.this.region
}

resource "google_project_service" "bigquery" {
  service                    = "bigquery.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

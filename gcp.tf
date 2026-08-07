data "google_client_config" "this" {}
data "google_project" "this" {}

locals {
  project_id = data.google_project.this.project_id

  region = data.google_client_config.this.region

  // The continent prefix of the environment's region, e.g. "us" from "us-central1".
  region_prefix = split("-", local.region)[0]

  // BigQuery has exactly two multi-regions, US and EU. There is no ASIA multi-region and
  // datasets cannot use a dual-region, so everything else falls back to the region itself.
  //
  // This mapping is deliberately narrower than gcp-gcs-bucket's, which does offer ASIA.
  multi_regions = {
    us     = "US"
    europe = "EU"
  }
  multi_region = lookup(local.multi_regions, local.region_prefix, local.region)
}

// Resolves any {{ }} interpolation in var.location, so a dataset can be placed in "whatever
// multi-region this environment lives in" and stay colocated with a bucket configured the
// same way. BigQuery load jobs require the dataset and the source bucket to share a location.
data "ns_env_variables" "location" {
  input_env_variables = tomap({
    GCP_REGION       = local.region
    GCP_MULTI_REGION = local.multi_region
    LOCATION         = var.location
  })
  input_secrets = tomap({})
}

locals {
  location = data.ns_env_variables.location.env_variables["LOCATION"]
}

resource "google_project_service" "bigquery" {
  service                    = "bigquery.googleapis.com"
  disable_dependent_services = false
  disable_on_destroy         = false
}

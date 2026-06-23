data "ns_workspace" "this" {}

// Generate a random suffix to ensure uniqueness of the dataset id
resource "random_string" "resource_suffix" {
  length  = 5
  lower   = true
  upper   = false
  numeric = false
  special = false
}

locals {
  labels     = data.ns_workspace.this.gcp_labels
  block_name = data.ns_workspace.this.block_name

  // BigQuery dataset ids only allow letters, numbers, and underscores.
  // Replace hyphens from the block ref so the generated id is always valid.
  dataset_id = replace("${data.ns_workspace.this.block_ref}-${random_string.resource_suffix.result}", "-", "_")
}

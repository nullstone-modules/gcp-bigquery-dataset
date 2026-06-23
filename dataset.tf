resource "google_bigquery_dataset" "this" {
  dataset_id    = local.dataset_id
  friendly_name = local.block_name
  description   = "${local.block_name}: Created by Nullstone"
  location      = local.location
  labels        = local.labels

  // 0 (the default) means tables never expire. Otherwise convert days to milliseconds.
  default_table_expiration_ms = var.default_table_expiration_days > 0 ? var.default_table_expiration_days * 24 * 60 * 60 * 1000 : null

  // When true, `tofu destroy` can remove a dataset that still contains tables.
  delete_contents_on_destroy = var.delete_contents_on_destroy

  depends_on = [google_project_service.bigquery]
}

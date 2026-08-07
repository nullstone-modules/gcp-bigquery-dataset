variable "location" {
  type        = string
  default     = "{{ GCP_MULTI_REGION }}"
  description = <<EOF
The location of the dataset: a multi-region (US, EU) or a region (e.g. us-central1).

This accepts a literal location, or one of these interpolations resolved against the environment's GCP region:

  {{ GCP_MULTI_REGION }}  the multi-region containing the environment's region (the default)
                          us-* => US, europe-* => EU, everything else => the region itself
  {{ GCP_REGION }}        the environment's region itself, e.g. us-central1

BigQuery has exactly two multi-regions, US and EU. There is no ASIA multi-region, and datasets cannot use a
dual-region, so an asia-*, northamerica-*, southamerica-*, australia-*, me-*, or africa-* environment
resolves to its own region. This is narrower than gcp-gcs-bucket's equivalent variable, which does offer ASIA.

Keep this colocated with any GCS bucket you load from. A load job requires the dataset and the source bucket
to be in the same regional or multi-regional location, and a cross-location load fails rather than costing
more. Leaving this and gcp-gcs-bucket's location both at their defaults colocates them in a us-* or europe-*
environment. Elsewhere the bucket's ASIA multi-region will not match this dataset's region, so set both
explicitly — to the region, or to a dual-region bucket that contains the dataset's region.

A dataset's location is permanent. Changing it after the first apply replaces the dataset.
EOF

  validation {
    condition     = var.location != ""
    error_message = "location must not be empty. Use a literal location, or {{ GCP_MULTI_REGION }} or {{ GCP_REGION }}."
  }
}

variable "default_table_expiration_days" {
  type        = number
  default     = 0
  description = <<EOF
The default lifetime, in days, of all tables created in the dataset.
When a table is created without an explicit expiration, it is automatically deleted this many days after creation.
The default of 0 means tables never expire.
EOF
}

variable "delete_contents_on_destroy" {
  type        = bool
  default     = false
  description = <<EOF
When enabled, destroying this workspace will delete the dataset even if it still contains tables.
While disabled (the default), a destroy will fail if the dataset is not empty, guarding against accidental data loss.
EOF
}

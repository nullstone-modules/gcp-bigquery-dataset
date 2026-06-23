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

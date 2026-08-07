// Optional connection to a Cloud KMS key. When connected, the dataset is encrypted with that
// customer-managed key instead of Google-managed encryption.
data "ns_connection" "cmek" {
  name     = "cmek"
  contract = "datastore/gcp/kms"
  optional = true
}

locals {
  cmek_key_id = try(data.ns_connection.cmek.outputs.key_id, "")
  has_cmek    = local.cmek_key_id != ""
}

// BigQuery encrypts through its own per-project service agent, not through the caller's
// credentials, so the agent is what needs the grant on the key.
data "google_bigquery_default_service_account" "this" {
  count = local.has_cmek ? 1 : 0
}

// Without this binding the dataset fails to create with a permission error that does not
// obviously point at the key, so the module makes the grant rather than documenting it.
//
// _iam_member and not _iam_binding: a binding is authoritative for the role and would strip
// every other member on the key, including any app granted use of it by gcp-kms-access.
resource "google_kms_crypto_key_iam_member" "bigquery" {
  count = local.has_cmek ? 1 : 0

  crypto_key_id = local.cmek_key_id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_bigquery_default_service_account.this[0].email}"
}

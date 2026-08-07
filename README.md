# gcp-bigquery-dataset
Creates a Google Cloud BigQuery dataset as a Nullstone datastore.

This module provisions a single BigQuery dataset and nothing else. BigQuery
tables and views are created by your application (or migration tooling) at
write time. To grant an app access to BigQuery, attach the
`gcp-bigquery-access` capability.

This module shares its output contract with `gcp-existing-bigquery-dataset`, so
you can swap between provisioning a new dataset and registering an existing one
without changing downstream connections.

## Location

`location` defaults to `{{ GCP_MULTI_REGION }}` — the BigQuery multi-region
containing the environment's GCP region. A `us-*` environment gets `US`,
`europe-*` gets `EU`.

| Value                    | Resolves to                                              |
|--------------------------|-----------------------------------------------------------|
| `{{ GCP_MULTI_REGION }}` | `US`, `EU`, or the environment's region (default)         |
| `{{ GCP_REGION }}`       | the environment's region, e.g. `us-central1`              |

A literal (`US`, `EU`, `asia-northeast1`) also works.

BigQuery has exactly two multi-regions, `US` and `EU`. There is **no** `ASIA`
multi-region, and datasets cannot use a dual-region. Every other environment —
`asia`, `northamerica`, `southamerica`, `australia`, `me`, `africa` — resolves
to its own region. This is deliberately narrower than `gcp-gcs-bucket`'s
equivalent variable, which does offer `ASIA`.

The location cannot be changed after the dataset is created. Changing it
replaces the dataset.

### Colocating with a GCS bucket

A BigQuery load job requires the dataset and the source bucket to be in the same
regional or multi-regional location. A cross-location load **fails** — it does
not merely cost more.

Leaving this and `gcp-gcs-bucket`'s `location` both at their defaults colocates
them in a `us-*` or `europe-*` environment: both resolve to `US` or `EU`.

Elsewhere they will not match, because the bucket's `{{ GCP_MULTI_REGION }}`
offers `ASIA` and this one cannot. In an `asia-*` environment, set both
explicitly — either both to `{{ GCP_REGION }}`, or the dataset to its region and
the bucket to a dual-region containing that region (`ASIA1` covers Tokyo and
Osaka).

## Naming

BigQuery dataset ids may only contain letters, numbers, and underscores. The id
is derived from the Nullstone block reference (with hyphens replaced by
underscores) plus a short random suffix to guarantee uniqueness.

## Customer-managed encryption (CMEK)

By default BigQuery encrypts the dataset with Google-managed keys. To use your
own key, connect a `cmek` connection to a Cloud KMS key — a `gcp-kms-key` block,
or anything satisfying the `datastore/gcp/kms` contract:

```yaml
connections:
  cmek: warehouse-key
```

When connected, the module sets the dataset's `default_encryption_configuration`,
which applies to every table created in the dataset that does not specify its own
key.

The module also grants the BigQuery service agent
`roles/cloudkms.cryptoKeyEncrypterDecrypter` on the key. BigQuery encrypts through
its own per-project service agent rather than the caller's credentials, so without
that grant the dataset fails to create with a permission error that does not
obviously point at the key. Wiring CMEK to a connection rather than a raw key name
is what makes the grant automatic.

Two constraints worth knowing before connecting one:

- **The key and the dataset must be location-compatible.** A regional dataset
  needs a key in the same region; a multi-region dataset needs a key in a matching
  multi-region. Since both default to the environment region, leaving both at
  their defaults works.
- **Losing the key loses the data.** Disabling or destroying the key version makes
  the dataset unreadable. `gcp-kms-key` defaults to a 30-day destroy window and
  sets `prevent_destroy` for exactly this reason.

## Table expiration

Set `default_table_expiration_days` greater than 0 to automatically delete
tables a fixed number of days after they are created (unless a table sets its
own expiration). The default of 0 means tables never expire.

## Data protection

`delete_contents_on_destroy` (default `false`) guards the dataset against
accidental data loss. While disabled, destroying the workspace fails if the
dataset still contains tables. Enable it to allow a destroy to remove a
non-empty dataset.

## Outputs

| Output             | Description                                                 |
|--------------------|-------------------------------------------------------------|
| `dataset_id`       | The id of the BigQuery dataset.                             |
| `dataset_location` | The location where the dataset resides.                     |
| `project_id`       | The project that owns the dataset.                          |
| `db_protocol`      | The protocol used to connect to the datastore (`bigquery`). |

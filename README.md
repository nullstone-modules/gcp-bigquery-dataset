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

The dataset is created in the region configured for the Nullstone environment
(injected via the provider configuration). The location cannot be changed after
the dataset is created.

## Naming

BigQuery dataset ids may only contain letters, numbers, and underscores. The id
is derived from the Nullstone block reference (with hyphens replaced by
underscores) plus a short random suffix to guarantee uniqueness.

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

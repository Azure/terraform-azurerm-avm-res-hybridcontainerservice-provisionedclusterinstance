# Default example

This deploys the module in its simplest form.

Provide real resource IDs for an existing Azure Local custom location and logical network. The example creates a disposable resource group by default, so the shared environment remains outside its Terraform state. For local use, set `resource_group_name` to deploy into an existing resource group and provide `ssh_public_key`; the E2E `pre.ps1` hook supplies a one-run key in CI.

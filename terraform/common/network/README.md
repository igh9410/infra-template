# Network Stack Split (dev/prod)

Use separate stacks from now on:

- `terraform/common/network/dev`
- `terraform/common/network/prod`

Legacy combined stack at `terraform/common/network` should no longer be used for apply.

## Migration from legacy combined state

1. Backup legacy state:

```bash
cd terraform/common/network
AWS_PROFILE=my-project terraform init -reconfigure
AWS_PROFILE=my-project terraform state pull > legacy-network-state-backup.json
```

2. Migrate dev VPC state into the new dev stack:

```bash
# In legacy stack
cd terraform/common/network
AWS_PROFILE=my-project terraform state mv -state-out=dev/network-dev-temp.tfstate module.dev_vpc module.vpc

# In new dev stack
cd terraform/common/network/dev
AWS_PROFILE=my-project terraform init -reconfigure
AWS_PROFILE=my-project terraform state push network-dev-temp.tfstate
AWS_PROFILE=my-project terraform plan
rm -f network-dev-temp.tfstate
```

3. For prod stack, recreate in the prod account via the dev account's assumed role:

```bash
cd terraform/common/network/prod
AWS_PROFILE=my-project terraform init -reconfigure
AWS_PROFILE=my-project terraform plan
AWS_PROFILE=my-project terraform apply
```

4. (Optional) delete old prod VPC in dev account manually after validation.

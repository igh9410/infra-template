# ECS Stack Split (dev/prod)

Use separate stacks from now on:

- `terraform/common/ecs/dev`
- `terraform/common/ecs/prod`

Legacy combined stack at `terraform/common/ecs` should no longer be used for apply.

## Migration from legacy combined state

1. Migrate the legacy dev ECS state to the new backend key. The script saves a backup first:

```bash
AWS_PROFILE=my-project STATE_BACKUP_PATH=terraform/common/ecs/legacy-ecs-state-backup.json \
  bash scripts/migrate-ecs-dev-state.sh
```

The migration script:

- pulls the legacy state from `common/ecs/terraform.tfstate`
- saves a backup to `terraform/common/ecs/legacy-ecs-state-backup.json`
- rewrites `module.dev_ecs_cluster` to `module.ecs_cluster` if needed
- pushes the migrated state to `common/ecs/dev/terraform.tfstate`
- refuses to overwrite a non-empty destination state

2. Reinitialize and verify the new dev stack:

```bash
AWS_PROFILE=my-project terraform -chdir=terraform/common/ecs/dev init -reconfigure
AWS_PROFILE=my-project terraform -chdir=terraform/common/ecs/dev plan
```

3. Create prod ECS cluster in the prod account:

```bash
AWS_PROFILE=my-project terraform -chdir=terraform/common/ecs/prod init -reconfigure
AWS_PROFILE=my-project terraform -chdir=terraform/common/ecs/prod plan
AWS_PROFILE=my-project terraform -chdir=terraform/common/ecs/prod apply
```

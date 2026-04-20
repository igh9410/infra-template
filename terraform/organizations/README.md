# AWS Organizations Bootstrap (3-account model)

This directory bootstraps a 3-account setup:

- Management account: `my-project-org`
- Development account: `my-project` (existing account)
- Production account: `my-project-prod` (new account)

## 1) Create organization + prod account

Directory: `terraform/organizations/bootstrap`

1. Create `terraform.tfvars` from `terraform.tfvars.example` and set:
- `prod_account_email` to a unique email for AWS account creation
- profile names if needed
2. Run:

```bash
cd terraform/organizations/bootstrap
terraform init
terraform apply
```

What this creates:
- AWS Organization with `ALL` features
- `dev` OU
- `prod` OU
- New prod account (`my-project-prod`) under `prod` OU

## 2) Invite existing dev account into the organization

Terraform output `dev_invite_command` prints the exact invite command.

After inviting, from dev profile (`my-project`):

```bash
aws organizations list-handshakes-for-account --filter ActionType=INVITE --profile my-project
aws organizations accept-handshake --handshake-id <HANDSHAKE_ID> --profile my-project
```

## 3) Bootstrap prod IAM access for dev account principals

Directory: `terraform/organizations/prod-access`

1. Create `terraform.tfvars` from `terraform.tfvars.example`
2. Set `prod_account_id` from output `prod_account_id` in step 1
3. Optional: set `dev_trusted_role_arns` to restrict who in dev can assume prod role
4. Run:

```bash
cd terraform/organizations/prod-access
terraform init
terraform apply
```

What this creates:
- Role in prod account (`MyProjectProdAccessFromDev` by default)
- Trust policy for dev account IAM principals
- Policy attachment(s), default `AdministratorAccess`

## 4) Configure AWS profile for prod

Use output `prod_profile_config_snippet` and add it to `~/.aws/config`.

Expected profile name:

```ini
[profile my-project-prod]
role_arn = arn:aws:iam::<prod-account-id>:role/MyProjectProdAccessFromDev
source_profile = my-project
region = ap-northeast-2
```

Verify:

```bash
aws sts get-caller-identity --profile my-project-prod
```

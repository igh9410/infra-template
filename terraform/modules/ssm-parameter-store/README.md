# ssm-parameter-store module

Creates AWS Systems Manager Parameter Store entries with names formatted as:

`/${environment_name}/${application_name}/${env_variable_name}`

The module automatically applies default tags:

- `Application = application_name`
- `Environment = environment_name`

Each parameter can be marked as sensitive:

- `sensitive = false` -> `String`
- `sensitive = true` -> `SecureString`

## Example

```hcl
module "frontend_ssm_parameters" {
  source = "../../modules/ssm-parameter-store"

  environment_name = "dev"
  application_name = "my-project-web-frontend"

  parameters = {
    BACKEND_API_URL = {
      value     = "https://dev-api.my-project.com"
      sensitive = false
    }
    SENTRY_AUTH_TOKEN = {
      value     = "replace-me"
      sensitive = true
    }
  }
}
```

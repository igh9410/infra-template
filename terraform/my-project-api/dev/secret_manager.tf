resource "aws_secretsmanager_secret" "app_secrets" {
  name                    = "/${local.env}/${local.application}/secret"
  description             = "Secret for ${local.application}"
  recovery_window_in_days = 0
  tags                    = local.tags
}

resource "aws_secretsmanager_secret_version" "app_secrets_val" {
  secret_id = aws_secretsmanager_secret.app_secrets.id
  secret_string = jsonencode({
    "spring.datasource.url"      = "jdbc:postgresql://${module.rdb.db_instance_address}/my-project_api_db"
    "spring.datasource.username" = var.db_username
    "spring.datasource.password" = var.db_password
    "spring.datasource.hikari.maximum-pool-size" : "10",
    "spring.datasource.hikari.minimum-idle" : "2",
  })
}
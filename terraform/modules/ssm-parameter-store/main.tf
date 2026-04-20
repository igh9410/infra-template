locals {
  default_tags = {
    Application = var.application_name
    Environment = var.environment_name
  }

  merged_tags = merge(local.default_tags, var.tags)
}

resource "aws_ssm_parameter" "this" {
  for_each = var.parameters

  name        = format("/%s/%s/%s", var.environment_name, var.application_name, each.key)
  description = try(each.value.description, null)
  type        = each.value.sensitive ? "SecureString" : "String"
  value       = each.value.value
  key_id      = each.value.sensitive ? var.kms_key_id : null
  tags        = local.merged_tags
}

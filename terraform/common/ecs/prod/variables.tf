variable "prod_account_id" {
  type        = string
  default     = "000000000000"
  description = "Production AWS account ID assumed by this stack."
}

variable "prod_access_role_name" {
  type        = string
  default     = "MyProjectProdAccessFromDev"
  description = "Role name in the production account assumed from the dev account."
}

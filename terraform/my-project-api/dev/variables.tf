variable "db_master_password" {
  type        = string
  sensitive   = true
  description = "The password for the master user of the database"
}

variable "db_username" {
  type        = string
  description = "The username for the database user"
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "The password for the database user"
}
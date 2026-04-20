

variable "region" {
  type        = string
  description = "AWS region, default Seoul region"
  default     = "ap-northeast-2"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR."
  default     = "10.0.0.0/16"
}

variable "nat_gateway_manual_addresses" {
  type = list(object({
    availability_zone = string
    allocation_ids    = list(string)
  }))
  description = "List of availability zone addresses for manual mode regional NAT Gateway. If empty, auto mode is used."
  default     = []
}

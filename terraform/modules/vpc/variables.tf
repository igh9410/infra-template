variable "name" {
  type        = string
  description = "Name prefix for VPC resources and Kubernetes cluster tags."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
}

variable "secondary_cidr_blocks" {
  type        = list(string)
  description = "List of secondary CIDR blocks to associate with the VPC. Max 4."
  default     = []

  validation {
    condition     = length(var.secondary_cidr_blocks) <= 4
    error_message = "secondary_cidr_blocks must be less than or equal to 4."
  }
}

variable "azs" {
  type        = list(string)
  description = "Availability zones for subnets."
}


variable "public_subnets" {
  description = "List of objects: { cidr, az, name }."
  type = list(object({
    cidr = string
    az   = string
    name = optional(string)
  }))
  default = []
  validation {
    condition     = alltrue([for s in var.public_subnets : contains(var.azs, s.az)])
    error_message = "Each public_subnet az must be included in var.azs."
  }
}


variable "public_routes" {
  description = "Additional routes for the public route table."
  type = list(object({
    destination_cidr_block      = optional(string)
    destination_ipv6_cidr_block = optional(string)
    destination_prefix_list_id  = optional(string)
    carrier_gateway_id          = optional(string)
    core_network_arn            = optional(string)
    egress_only_gateway_id      = optional(string)
    gateway_id                  = optional(string)
    nat_gateway_id              = optional(string)
    local_gateway_id            = optional(string)
    network_interface_id        = optional(string)
    transit_gateway_id          = optional(string)
    vpc_endpoint_id             = optional(string)
    vpc_peering_connection_id   = optional(string)
  }))
  default = []
}

variable "private_subnets" {
  description = "List of objects: { cidr, az, enable_nat, name, routes }."
  type = list(object({
    cidr       = string
    az         = string
    enable_nat = bool
    name       = optional(string)
    routes = optional(list(object({
      destination_cidr_block      = optional(string)
      destination_ipv6_cidr_block = optional(string)
      destination_prefix_list_id  = optional(string)
      carrier_gateway_id          = optional(string)
      core_network_arn            = optional(string)
      egress_only_gateway_id      = optional(string)
      gateway_id                  = optional(string)
      nat_gateway_id              = optional(string)
      local_gateway_id            = optional(string)
      network_interface_id        = optional(string)
      transit_gateway_id          = optional(string)
      vpc_endpoint_id             = optional(string)
      vpc_peering_connection_id   = optional(string)
    })), [])
  }))
  default = []

  validation {
    condition     = alltrue([for s in var.private_subnets : contains(var.azs, s.az)])
    error_message = "Each private_subnet az must be included in var.azs."
  }
}

variable "nat_gateway_enabled" {
  type        = bool
  description = "Whether to create a regional NAT Gateway in auto mode."
  default     = true

  validation {
    condition     = var.nat_gateway_enabled || !anytrue([for s in var.private_subnets : s.enable_nat])
    error_message = "nat_gateway_enabled must be true when any private subnet has enable_nat = true."
  }
}

variable "nat_gateway_manual_addresses" {
  type = list(object({
    availability_zone = string
    allocation_ids    = list(string)
  }))
  description = "List of availability zone addresses for manual mode regional NAT Gateway. If empty, auto mode is used."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Common tags to apply to resources."
  default     = {}
}

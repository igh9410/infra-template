variable "name" {
  type        = string
  description = "Name prefix for EKS resources."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID for the cluster security group."
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for node groups."
}

variable "eks_version" {
  type        = string
  description = "EKS Kubernetes version."
  default     = "1.34"
}

variable "authentication_mode" {
  type        = string
  description = "The authentication mode for the cluster. Valid values are CONFIG_MAP, API or API_AND_CONFIG_MAP."
  default     = "API_AND_CONFIG_MAP"
}

variable "access_entries" {
  type = map(object({
    principal_arn     = string
    kubernetes_groups = optional(list(string))
    type              = optional(string, "STANDARD")
    policy_associations = optional(map(object({
      policy_arn = string
      access_scope = object({
        type       = string
        namespaces = optional(list(string))
      })
    })), {})
  }))
  description = "Map of EKS access entries to create."
  default     = {}
}

variable "admin_users" {
  type        = list(string)
  description = "List of IAM user names (e.g. <replace-me>) to grant cluster admin access via Access Entry."
  default     = []
}

variable "addons" {
  type = map(object({
    addon_version            = optional(string)
    resolve_conflicts        = optional(string, "OVERWRITE")
    service_account_role_arn = optional(string)
    configuration_values     = optional(string)
  }))
  description = "Map of EKS addons to create."
  default     = {}
}

variable "node_groups" {
  type = map(object({
    node_group_name = optional(string)
    subnet_ids      = optional(list(string))
    instance_types  = optional(list(string), ["t4g.small"])
    capacity_type   = optional(string, "ON_DEMAND")
    ami_type        = optional(string)
    desired_size    = number
    min_size        = number
    max_size        = number
    max_unavailable = optional(number, 1)
    labels          = optional(map(string))
    taints = optional(list(object({
      key    = string
      value  = string
      effect = string
    })))
  }))
  description = "Map of managed node groups to create."
  default     = {}
  validation {
    condition = alltrue([
      for node_group in var.node_groups : (
        node_group.capacity_type == "ON_DEMAND" ? (node_group.desired_size >= node_group.min_size && node_group.desired_size <= node_group.max_size) : true
      )
    ])
    error_message = "For ON_DEMAND capacity type, desired_size must be between min_size and max_size."
  }
  validation {
    condition = alltrue([
      for node_group in var.node_groups : (
        node_group.max_unavailable == null || node_group.max_unavailable > 0
      )
    ])
    error_message = "max_unavailable must be greater than 0 if specified."
  }
}

variable "fargate_profiles" {
  type = map(object({
    fargate_profile_name = optional(string)
    subnet_ids           = optional(list(string))
    selectors = list(object({
      namespace = string
      labels    = optional(map(string))
    }))
  }))
  description = "Map of Fargate profiles to create."
  default     = {}
}


variable "additional_node_sg_inbound" {
  type = map(object({
    description                  = optional(string)
    ip_protocol                  = optional(string, "-1") # -1 for all protocols
    from_port                    = optional(number)
    to_port                      = optional(number)
    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    referenced_security_group_id = string
  }))
  description = "Map of additional inbound rules for the node security group."
  default     = {}
  validation {
    condition = alltrue([
      for rule in var.additional_node_sg_inbound : (
        rule.ip_protocol == "-1" ? (rule.from_port == null && rule.to_port == null) : true
      )
    ])
    error_message = "If ip_protocol is set to -1, from_port and to_port must not be defined."
  }
}

variable "tags" {
  type        = map(string)
  description = "Common tags to apply to resources."
  default     = {}
}

module "elasticache" {
  source  = "terraform-aws-modules/elasticache/aws"
  version = "1.10.3"

  replication_group_id = "${local.env}-${local.application}-valkey"

  engine         = "valkey"
  engine_version = "8.2"
  node_type      = "cache.t4g.micro"

  # Single node configuration
  num_cache_nodes = 1

  transit_encryption_enabled = true
  maintenance_window         = "sun:05:00-sun:09:00"
  apply_immediately          = true

  # Security Group
  vpc_id = data.aws_vpc.vpc.id
  security_group_rules = {
    ingress_all = {
      description = "All traffic"
      from_port   = 6379
      to_port     = 6379
      protocol    = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
    }
    # ingress_ecs = {
    #   description              = "MyProject API traffic"
    #   from_port                = 6379
    #   to_port                  = 6379
    #   protocol                 = "tcp"
    #   source_security_group_id = module.my-project_api_service.security_group_id
    # }
  }

  # Subnet Group
  subnet_group_name        = "${local.env}-${local.application}-valkey-subnet"
  subnet_group_description = "Valkey replication group subnet group"
  subnet_ids               = ["subnet-038ed640fe7aea11b", "subnet-0f6e578a8393f379c"]

  # Parameter Group
  create_parameter_group      = true
  parameter_group_name        = "${local.env}-${local.application}-valkey"
  parameter_group_family      = "valkey8"
  parameter_group_description = "Valkey parameter group"
  parameters = [
    {
      name  = "latency-tracking"
      value = "yes"
    }
  ]

  tags = local.tags
}
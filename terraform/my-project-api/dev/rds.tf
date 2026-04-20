module "rdb" {
  source     = "terraform-aws-modules/rds/aws"
  version    = "6.13.1"
  identifier = "${local.env}-${local.application}-db"

  engine                   = "postgres"
  engine_version           = "17"
  engine_lifecycle_support = "open-source-rds-extended-support-disabled"
  instance_class           = "db.t4g.micro"
  allocated_storage        = 20

  db_name  = "my-project_api_db"
  username = "postgres"
  port     = "5432"

  manage_master_user_password         = false
  password                            = var.db_master_password
  iam_database_authentication_enabled = false

  publicly_accessible = true

  vpc_security_group_ids = [aws_security_group.db_sg.id]

  maintenance_window      = "sun:03:00-sun:06:00"
  backup_window           = "00:00-03:00"
  backup_retention_period = 1


  create_monitoring_role = false

  create_db_subnet_group = true
  subnet_ids             = ["subnet-038ed640fe7aea11b", "subnet-0f6e578a8393f379c"] # dev-vpc-public-ap-northeast-2a, dev-vpc-public-ap-northeast-2b
  family                 = "postgres17"
  parameters = [
    {
      name  = "autovacuum"
      value = 1
    },
    {
      name  = "client_encoding"
      value = "utf8"
    }
  ]

  tags = local.tags
}

resource "aws_security_group" "db_sg" {
  name        = "${local.env}-${local.application}-db-sg"
  description = "Security group for ${local.application} Postgresql DB"
  vpc_id      = data.aws_vpc.vpc.id
}

resource "aws_vpc_security_group_ingress_rule" "db_sg_ingress" {
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.db_sg.id
  from_port         = 5432
  to_port           = 5432
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "db_sg_egress" {
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.db_sg.id
  from_port         = 0
  to_port           = 65535
  cidr_ipv4         = "0.0.0.0/0"
}
module "my-project_api_service" {
  source                            = "terraform-aws-modules/ecs/aws//modules/service"
  version                           = "6.10.0"
  name                              = "${local.env}-${local.application}"
  vpc_id                            = data.aws_vpc.vpc.id
  cluster_arn                       = data.aws_ecs_cluster.ecs_cluster.arn
  assign_public_ip                  = true
  network_mode                      = "awsvpc"
  health_check_grace_period_seconds = 180
  cpu                               = 512
  memory                            = 1024
  deployment_circuit_breaker = {
    enable   = true
    rollback = true
  }

  container_definitions = {
    "${local.application}" = {
      cpu               = 512
      memory            = 1024
      essential         = true
      image             = data.aws_ecr_image.service_image.image_uri
      memoryReservation = 100
      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
          hostPort      = 8080
        }
      ]
      environment = [
        {
          name  = "JAVA_OPTS"
          value = "-Xms256m -Xmx384m -XX:MaxRAMPercentage=75.0 -XX:+UseG1GC -XX:+UseStringDeduplication -Djava.security.egd=file:/dev/./urandom"
        }
      ]

      cloudwatch_logging_options = {
        enabled         = true
        log_group_name  = "/ecs/${local.env}/${local.application}"
        log_stream_name = "${local.env}-${local.application}"
      }
      readonlyRootFilesystem = false
    }
  }
  subnet_ids = ["subnet-038ed640fe7aea11b", "subnet-0f6e578a8393f379c"]
  security_group_ingress_rules = {
    alb_8080 = {
      description                  = "Service port"
      from_port                    = 8080
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.alb.security_group_id
    }
  }
  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  load_balancer = {
    service = {
      target_group_arn = module.alb.target_groups["${local.application}-service"].arn
      container_name   = "${local.application}"
      container_port   = 8080
    }
  }

  task_exec_iam_role_name = "${local.env}-${local.application}-task-exec-role"

  # List 형식으로 변경
  task_exec_iam_statements = [
    {
      effect    = "Allow"
      actions   = ["s3:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["sqs:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["dynamodb:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["sns:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      resources = ["*"]
    }
  ]

  tasks_iam_role_name = "${local.env}-${local.application}-task-role"
  tasks_iam_role_statements = [
    {
      effect    = "Allow"
      actions   = ["s3:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["sqs:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["dynamodb:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["sns:*"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      resources = ["*"]
    },
    {
      effect    = "Allow"
      actions   = ["cloudwatch:PutMetricData", "cloudwatch:GetMetricData", "cloudwatch:ListMetrics"]
      resources = ["*"]
    }
  ]
  tags = {
    Environment = local.env
    Application = local.application
  }
}
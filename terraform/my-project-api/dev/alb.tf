module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "10.4.0"
  name    = "${local.env}-${local.application}-alb"
  vpc_id  = data.aws_vpc.vpc.id
  subnets = ["subnet-038ed640fe7aea11b", "subnet-0f6e578a8393f379c"]

  # Security Group
  security_group_ingress_rules = {
    all_http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      description = "HTTP web traffic"
      cidr_ipv4   = "0.0.0.0/0"
    }
    all_https = {
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      description = "HTTPS web traffic"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }
  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  target_groups = {
    "${local.application}-service" = {
      name                 = "${local.env}-${local.application}"
      backend_protocol     = "HTTP"
      backend_port         = 8080
      target_type          = "ip"
      deregistration_delay = 300
      create_attachment    = false
      health_check = {

        enabled             = true
        path                = "/actuator/health"
        matcher             = "200"
        interval            = 30
        timeout             = 10
        healthy_threshold   = 2
        unhealthy_threshold = 5

      }
    }
  }

  tags = {
    Environment = local.env
    Application = local.application
  }


  listeners = {
    http-https-redirect = {
      port     = 80
      protocol = "HTTP"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
    https = {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = "arn:aws:acm:ap-northeast-2:000000000000:certificate/<replace-me>"

      forward = {
        target_group_key = "${local.application}-service"
      }
    }
  }

}
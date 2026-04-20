resource "aws_lb" "cluster_alb" {
  name               = "${local.name}-cluster-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = data.aws_subnets.public_subnets.ids
}

resource "aws_lb_target_group" "cluster_alb_http_target_group" { # HTTPS 인증서 없기에 우선 HTTP만 허용. 
  name        = "${local.name}-http-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id
  target_type = "ip"
  health_check {
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "cluster_alb_http_listener" { # 프로덕션에서는 redirect to HTTPS 로직 추가 필요.
  load_balancer_arn = aws_lb.cluster_alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type = "redirect"
    redirect {
      host        = "www.example.com"
      path        = "/"
      protocol    = "HTTP"
      status_code = "HTTP_302"
    }
  }
}

resource "aws_lb_listener_rule" "nginx" {
  listener_arn = aws_lb_listener.cluster_alb_http_listener.arn
  priority     = 1

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.cluster_alb_http_target_group.arn
  }

  condition {
    host_header {
      values = ["nginx.example.com"]
    }
  }
}
